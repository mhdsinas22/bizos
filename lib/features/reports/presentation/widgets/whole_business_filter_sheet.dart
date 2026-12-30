import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:material_ui/material_ui.dart';

class WholeBusinessFilterSheet extends StatefulWidget {
  final List<BusinessModel> allBusinesses;
  final Set<String> initialSelectedIds;
  final ValueChanged<List<BusinessModel>> onApply;

  const WholeBusinessFilterSheet({
    super.key,
    required this.allBusinesses,
    required this.initialSelectedIds,
    required this.onApply,
  });

  @override
  State<WholeBusinessFilterSheet> createState() =>
      WholeBusinessFilterSheetState();
}

class WholeBusinessFilterSheetState extends State<WholeBusinessFilterSheet> {
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<String>.from(widget.initialSelectedIds);
    if (_selectedIds.isEmpty && widget.allBusinesses.isNotEmpty) {
      _selectedIds = widget.allBusinesses.map((b) => b.id).toSet();
    }
  }

  bool get _isAllSelected =>
      widget.allBusinesses.isNotEmpty &&
      _selectedIds.length == widget.allBusinesses.length;

  void _toggleAll() {
    setState(() {
      if (_isAllSelected) {
        // Keep first business selected so selection is never empty
        _selectedIds = {widget.allBusinesses.first.id};
      } else {
        _selectedIds = widget.allBusinesses.map((b) => b.id).toSet();
      }
    });
  }

  void _toggleBusiness(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        if (_selectedIds.length > 1) {
          _selectedIds.remove(id);
        }
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _applySelection() {
    final chosen = widget.allBusinesses
        .where((b) => _selectedIds.contains(b.id))
        .toList();
    if (chosen.isEmpty) return;
    widget.onApply(chosen);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F1524) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(
          color: isDark ? const Color(0xFF1E283D) : const Color(0xFFE2E8F0),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(
                        alpha: isDark ? 0.20 : 0.14,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.domain_rounded,
                      size: 20,
                      color: isDark
                          ? AppTheme.primaryLightColor
                          : AppTheme.primaryDarkColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Whole Business Scope',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Combine all businesses or filter specific entities',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Material(
                color: _isAllSelected
                    ? AppTheme.primaryColor.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      )
                    : (isDark
                          ? const Color(0xFF151D2E)
                          : const Color(0xFFF8FAFC)),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: _toggleAll,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _isAllSelected
                            ? AppTheme.primaryColor
                            : (isDark
                                  ? const Color(0xFF1E283D)
                                  : const Color(0xFFE2E8F0)),
                        width: _isAllSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.hub_rounded,
                          size: 20,
                          color: _isAllSelected
                              ? AppTheme.primaryDarkColor
                              : (isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF475569)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Whole Business (All ${widget.allBusinesses.length} Businesses)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'Analyze combined totals across your entire portfolio',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _isAllSelected
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: _isAllSelected
                              ? AppTheme.primaryColor
                              : const Color(0xFF94A3B8),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: widget.allBusinesses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final b = widget.allBusinesses[index];
                  final isSelected = _selectedIds.contains(b.id);

                  return Material(
                    color: isSelected
                        ? (isDark
                              ? const Color(0xFF1A2236)
                              : const Color(0xFFF6FBEF))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => _toggleBusiness(b.id),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF161F30)
                                    : AppTheme.primaryColor.withValues(
                                        alpha: 0.14,
                                      ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  b.name.isNotEmpty
                                      ? b.name[0].toUpperCase()
                                      : 'B',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                    color: isDark
                                        ? AppTheme.primaryLightColor
                                        : AppTheme.primaryDarkColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  if (b.type.isNotEmpty)
                                    Text(
                                      b.type,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              isSelected
                                  ? Icons.check_box_rounded
                                  : Icons.check_box_outline_blank_rounded,
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : const Color(0xFF94A3B8),
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _applySelection,
                  icon: const Icon(Icons.analytics_rounded, size: 19),
                  label: Text(
                    _isAllSelected
                        ? 'Analyze Whole Business (${widget.allBusinesses.length})'
                        : (_selectedIds.length == 1
                              ? 'Analyze Selected Business'
                              : 'Analyze ${_selectedIds.length} Selected Businesses'),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
