import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface SendInvitationRequest {
  invitation_id: string;
  caller_user_id?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const supabaseServiceRoleKey =
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    if (!supabaseUrl || !supabaseServiceRoleKey) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "Supabase environment variables are not configured",
        }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const authHeader = req.headers.get("Authorization") ?? "";
    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const adminClient = createClient(supabaseUrl, supabaseServiceRoleKey);

    const body: SendInvitationRequest = await req.json();
    const invitationId = body.invitation_id?.trim();

    if (!invitationId) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "invitation_id is required",
        }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Resolve authenticated user profile
    let callerProfileId: string | null = null;
    const {
      data: { user: authUser },
    } = await userClient.auth.getUser();

    if (authUser?.id) {
      const { data: profileRow } = await adminClient
        .from("users")
        .select("id")
        .or(`auth_user_id.eq.${authUser.id},id.eq.${authUser.id}`)
        .maybeSingle();
      callerProfileId = profileRow?.id ?? null;
    }

    if (!callerProfileId && body.caller_user_id) {
      const { data: fallbackRow } = await adminClient
        .from("users")
        .select("id")
        .eq("id", body.caller_user_id)
        .maybeSingle();
      callerProfileId = fallbackRow?.id ?? null;
    }

    if (!callerProfileId) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "Authentication required to send business invitation emails",
        }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Fetch invitation details from database (do not trust client-supplied business/email fields)
    const { data: invitation, error: invError } = await adminClient
      .from("business_invitations")
      .select(
        "id, business_id, invited_user_id, invited_email, invited_by, role, access_level, permissions, token, status, expires_at",
      )
      .eq("id", invitationId)
      .maybeSingle();

    if (invError || !invitation) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "Invitation record not found",
        }),
        {
          status: 404,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    if (invitation.status !== "pending") {
      return new Response(
        JSON.stringify({
          success: false,
          error: `Invitation status is '${invitation.status}', cannot send email`,
        }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Verify caller has permission on this business
    const { data: hasPerm } = await adminClient.rpc(
      "has_business_permission",
      {
        p_business_id: invitation.business_id,
        p_permission: "invite_business_members",
        p_user_id: callerProfileId,
      },
    );

    if (!hasPerm) {
      return new Response(
        JSON.stringify({
          success: false,
          error:
            "Not authorized to send invitation emails for this business",
        }),
        {
          status: 403,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Fetch business & inviter details
    const [{ data: business }, { data: inviter }, { data: invitedUser }] =
      await Promise.all([
        adminClient
          .from("businesses")
          .select("id, business_name, business_type")
          .eq("id", invitation.business_id)
          .maybeSingle(),
        adminClient
          .from("users")
          .select("id, name, email")
          .eq("id", invitation.invited_by)
          .maybeSingle(),
        invitation.invited_user_id
          ? adminClient
            .from("users")
            .select("id, name, email")
            .eq("id", invitation.invited_user_id)
            .maybeSingle()
          : Promise.resolve({ data: null }),
      ]);

    const businessName = business?.business_name ?? "Your Business";
    const inviterName = inviter?.name ?? inviter?.email ?? "A Business Owner";
    const recipientName = invitedUser?.name ?? invitation.invited_email;
    const accessLevelLabel =
      invitation.access_level === "full"
        ? "Full Access (All Permissions)"
        : "Custom Access";
    const expiresDate = new Date(invitation.expires_at).toLocaleDateString(
      "en-US",
      {
        year: "numeric",
        month: "short",
        day: "numeric",
      },
    );

    const appInviteBaseUrl =
      Deno.env.get("APP_INVITE_BASE_URL") ?? "https://haptic.app/invite";
    const acceptanceLink = `${appInviteBaseUrl}?token=${encodeURIComponent(
      invitation.token,
    )}&invitation_id=${encodeURIComponent(invitation.id)}`;

    const resendApiKey = Deno.env.get("RESEND_API_KEY");
    const resendFromEmail =
      Deno.env.get("RESEND_FROM_EMAIL") ?? "Haptic One <onboarding@resend.dev>";

    if (!resendApiKey) {
      await adminClient
        .from("business_invitations")
        .update({
          email_delivery_status: "provider_not_configured",
          email_delivery_error:
            "RESEND_API_KEY secret is not configured in Supabase Edge Function secrets. In-app invitation is active.",
          updated_at: new Date().toISOString(),
        })
        .eq("id", invitation.id);

      return new Response(
        JSON.stringify({
          success: true,
          emailSent: false,
          status: "provider_not_configured",
          message:
            "In-app invitation is active. To enable outbound emails, configure RESEND_API_KEY and RESEND_FROM_EMAIL in Supabase Edge Function secrets.",
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const permissionsList: string[] = Array.isArray(invitation.permissions)
      ? invitation.permissions.map((p: unknown) =>
        String(p).replace(/_/g, " "),
      )
      : [];

    const permissionsHtml =
      invitation.access_level === "full"
        ? `<p style="margin:8px 0;color:#1e293b;"><strong>All 31 business module permissions enabled</strong> (Dashboard, Invoices, Customers, Products, Tasks, Income, Expenses, Money Management, Reports, and Team Settings).</p>`
        : permissionsList.length > 0
          ? `<p style="margin:8px 0;color:#1e293b;"><strong>Included Permissions (${permissionsList.length}):</strong> ${permissionsList
            .slice(0, 15)
            .join(", ")}${permissionsList.length > 15
              ? ` and ${permissionsList.length - 15} more`
              : ""
          }</p>`
          : `<p style="margin:8px 0;color:#64748b;">Custom module access configured by the business owner.</p>`;

    const htmlBody = `
      <div style="font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;max-width:560px;margin:0 auto;padding:24px;border:1px solid #e2e8f0;border-radius:16px;background:#ffffff;">
        <h2 style="margin:0 0 12px;color:#0f172a;">You've been invited to join ${businessName}</h2>
        <p style="color:#475569;line-height:1.5;">Hi ${recipientName},</p>
        <p style="color:#475569;line-height:1.5;">
          <strong>${inviterName}</strong> has invited you to collaborate on <strong>${businessName}</strong> in Haptic One.
        </p>
        <div style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:12px;padding:16px;margin:20px 0;">
          <p style="margin:4px 0;color:#0f172a;"><strong>Business:</strong> ${businessName}</p>
          <p style="margin:4px 0;color:#0f172a;"><strong>Invited By:</strong> ${inviterName}</p>
          <p style="margin:4px 0;color:#0f172a;"><strong>Access Level:</strong> ${accessLevelLabel}</p>
          <p style="margin:4px 0;color:#0f172a;"><strong>Expires On:</strong> ${expiresDate}</p>
          ${permissionsHtml}
        </div>
        <p style="color:#475569;line-height:1.5;">
          Open the Haptic One application and sign in with <strong>${invitation.invited_email}</strong> to review and accept or decline this invitation directly from your dashboard, or use the secure link below:
        </p>
        <div style="margin:24px 0;text-align:center;">
          <a href="${acceptanceLink}" style="display:inline-block;background:#0f172a;color:#ffffff;text-decoration:none;padding:12px 24px;border-radius:10px;font-weight:600;">
            Review &amp; Accept Invitation
          </a>
        </div>
        <p style="color:#94a3b8;font-size:12px;margin-top:24px;">
          This invitation expires on ${expiresDate}. For security, only the authenticated account matching ${invitation.invited_email} can accept this invitation.
        </p>
      </div>
    `;

    const resendResponse = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${resendApiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        from: resendFromEmail,
        to: [invitation.invited_email],
        subject: `${inviterName} invited you to join ${businessName} (${accessLevelLabel})`,
        html: htmlBody,
      }),
    });

    const resendData = await resendResponse.json();

    if (!resendResponse.ok) {
      const errorMsg =
        resendData?.message ??
        resendData?.error ??
        `HTTP ${resendResponse.status}`;
      await adminClient
        .from("business_invitations")
        .update({
          email_delivery_status: "failed",
          email_delivery_error: String(errorMsg),
          updated_at: new Date().toISOString(),
        })
        .eq("id", invitation.id);

      return new Response(
        JSON.stringify({
          success: true,
          emailSent: false,
          status: "failed",
          error: String(errorMsg),
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    await adminClient
      .from("business_invitations")
      .update({
        email_delivery_status: "sent",
        email_delivery_error: null,
        last_sent_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      })
      .eq("id", invitation.id);

    return new Response(
      JSON.stringify({
        success: true,
        emailSent: true,
        status: "sent",
        emailId: resendData?.id ?? null,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    return new Response(
      JSON.stringify({
        success: false,
        error: message,
      }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
});
