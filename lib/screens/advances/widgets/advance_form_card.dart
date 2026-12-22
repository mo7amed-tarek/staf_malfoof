import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class AdvanceFormCard extends StatefulWidget {
  const AdvanceFormCard({
    super.key,
    required this.isSubmitting,
    required this.onSubmit,
    this.isAdvancesOpen = true,
    this.maxAdvanceAmount = 0,
  });

  final bool isSubmitting;
  final bool isAdvancesOpen;
  final double maxAdvanceAmount;
  final Future<bool> Function({
    required double amount,
    required String reason,
  }) onSubmit;

  @override
  State<AdvanceFormCard> createState() => _AdvanceFormCardState();
}

class _AdvanceFormCardState extends State<AdvanceFormCard> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  int? _selectedQuickAmount;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_syncQuickSelection);
  }

  void _syncQuickSelection() {
    final parsed = double.tryParse(_amountController.text.trim());
    final match = AppConstants.quickAdvanceAmounts.contains(parsed?.toInt()) &&
            parsed == parsed?.roundToDouble()
        ? parsed?.toInt()
        : null;
    if (match != _selectedQuickAmount) {
      setState(() => _selectedQuickAmount = match);
    }
  }

  @override
  void dispose() {
    _amountController.removeListener(_syncQuickSelection);
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _selectQuickAmount(int amount) {
    _amountController.text = amount.toString();
    _amountController.selection = TextSelection.fromPosition(
      TextPosition(offset: _amountController.text.length),
    );
    setState(() => _selectedQuickAmount = amount);
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());
    final reason = _reasonController.text.trim();

    final ok = await widget.onSubmit(amount: amount, reason: reason);
    if (ok && mounted) {
      _amountController.clear();
      _reasonController.clear();
      setState(() => _selectedQuickAmount = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.add_card_rounded,
                  color: AppColors.orange,
                  size: 22,
                ),
                SizedBox(width: 8),
                Text(
                  'تقديم طلب سلفة جديد',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (widget.maxAdvanceAmount > 0) ...[
              const SizedBox(height: 6),
              Text(
                'الحد الأقصى للسلفة: ${_formatAmount(widget.maxAdvanceAmount)} ج.م',
                style: const TextStyle(
                  color: AppColors.orangeDarkInk,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'المبلغ المطلوب (ج.م)',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _amountController,
              enabled: !widget.isSubmitting,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'مثال: 1000',
                prefixIcon: Icon(
                  Icons.payments_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                suffixText: 'ج.م',
                suffixStyle: TextStyle(
                  color: AppColors.orangeDarkInk,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) {
                  return 'أدخل المبلغ المطلوب';
                }
                final parsed = double.tryParse(v);
                if (parsed == null || parsed <= 0) {
                  return 'أدخل مبلغاً صحيحاً أكبر من صفر';
                }
                if (widget.maxAdvanceAmount > 0 &&
                    parsed > widget.maxAdvanceAmount) {
                  return 'المبلغ يتجاوز الحد الأقصى المسموح (${_formatAmount(widget.maxAdvanceAmount)} ج.م)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.quickAdvanceAmounts.map((amount) {
                final selected = _selectedQuickAmount == amount;
                return InkWell(
                  onTap: widget.isSubmitting
                      ? null
                      : () => _selectQuickAmount(amount),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.orange : AppColors.canvas,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? AppColors.orange : AppColors.border,
                      ),
                    ),
                    child: Text(
                      '$amount ج.م',
                      style: TextStyle(
                        color:
                            selected ? AppColors.white : AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'سبب السلفة / ملاحظات',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _reasonController,
              enabled: !widget.isSubmitting,
              maxLines: 3,
              minLines: 2,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                hintText: 'اكتب سبب طلب السلفة (اختياري أو توضيح للأدمن)...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: (widget.isSubmitting || !widget.isAdvancesOpen)
                  ? null
                  : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                disabledBackgroundColor:
                    AppColors.orange.withValues(alpha: 0.55),
                foregroundColor: AppColors.white,
              ),
              icon: widget.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 19),
              label: Text(
                widget.isSubmitting ? 'جاري الإرسال...' : 'إرسال طلب السلفة',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }
}
