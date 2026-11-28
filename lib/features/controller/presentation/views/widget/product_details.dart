import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetails extends StatefulWidget {
  const ProductDetails({super.key, required this.webProductModel});

  final WebProductModel webProductModel;

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  late WebProductModel product;

  late final TextEditingController nameController;
  late final TextEditingController detailsController;
  late final TextEditingController sizeController;
  late final TextEditingController thicknessController;
  late final TextEditingController countController;

  bool editing = false;
  bool saving = false;

  @override
  void initState() {
    super.initState();

    product = widget.webProductModel;

    nameController = TextEditingController(text: product.productName);

    detailsController = TextEditingController(text: product.details ?? '');

    sizeController = TextEditingController(text: product.size ?? '');

    thicknessController = TextEditingController(text: product.thickness ?? '');

    countController = TextEditingController(text: product.countPerOne ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    detailsController.dispose();
    sizeController.dispose();
    thicknessController.dispose();
    countController.dispose();

    super.dispose();
  }

  void _cancel() {
    setState(() {
      nameController.text = product.productName;
      detailsController.text = product.details ?? '';
      sizeController.text = product.size ?? '';
      thicknessController.text = product.thickness ?? '';
      countController.text = product.countPerOne ?? '';

      editing = false;
    });
  }

  Future<void> _save() async {
    if (saving) return;

    final updatedProduct = product.copyWith(
      productName: nameController.text.trim(),
      details: detailsController.text.trim(),
      size: sizeController.text.trim(),
      thickness: thicknessController.text.trim(),
      countPerOne: countController.text.trim(),
    );

    setState(() {
      saving = true;
    });

    await context.read<WebsiteProductCubit>().updateProduct(updatedProduct);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<WebsiteProductCubit, WebsiteProductState>(
      listener: (context, state) {
        if (!mounted) return;

        // ============================================
        // PRODUCT UPDATED
        // ============================================

        if (state is WebsiteProductUpdated) {
          setState(() {
            product = state.product;
            saving = false;
            editing = false;

            nameController.text = product.productName;
            detailsController.text = product.details ?? '';
            sizeController.text = product.size ?? '';
            thicknessController.text = product.thickness ?? '';
            countController.text = product.countPerOne ?? '';
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم تحديث المنتج بنجاح')),
          );
        }

        // ============================================
        // FAILURE
        // ============================================

        if (state is WebsiteProductFailure) {
          setState(() {
            saving = false;
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure.errMessage)));
        }
      },
      child: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: .35,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: .15),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ============================================
              // PRODUCT NAME
              // ============================================
              Row(
                children: [
                  Expanded(
                    child: editing
                        ? TextField(
                            controller: nameController,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'اسم المنتج',
                              border: OutlineInputBorder(),
                            ),
                          )
                        : Text(
                            product.productName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),

                  const SizedBox(width: 12),

                  if (!editing)
                    IconButton(
                      tooltip: 'تعديل',
                      onPressed: () {
                        setState(() {
                          editing = true;
                        });
                      },
                      icon: const Icon(Icons.edit_outlined),
                    )
                  else ...[
                    IconButton(
                      tooltip: 'إلغاء',
                      onPressed: saving ? null : _cancel,
                      icon: const Icon(Icons.close),
                    ),
                    IconButton(
                      tooltip: 'حفظ',
                      onPressed: saving ? null : _save,
                      icon: saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),

              // ============================================
              // DETAILS TITLE
              // ============================================
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'التفاصيل',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ============================================
              // DETAILS
              // ============================================
              if (editing)
                TextField(
                  controller: detailsController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'الوصف',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                )
              else if (product.details?.trim().isNotEmpty == true)
                Text(
                  product.details!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.8,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

              const SizedBox(height: 20),

              // ============================================
              // SIZE
              // ============================================
              _editRow(
                title: 'المقاس',
                icon: Icons.straighten_outlined,
                controller: sizeController,
                value: product.size ?? '',
              ),

              const Divider(height: 24),

              // ============================================
              // THICKNESS
              // ============================================
              _editRow(
                title: 'السمك',
                icon: Icons.layers_outlined,
                controller: thicknessController,
                value: product.thickness ?? '',
              ),

              const Divider(height: 24),

              // ============================================
              // COUNT
              // ============================================
              _editRow(
                title: 'عدد الورق لكل كيلو',
                icon: Icons.numbers_outlined,
                controller: countController,
                value: product.countPerOne ?? '',
              ),

              // ============================================
              // SAVE BUTTON
              // ============================================
              if (editing) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: saving ? null : _save,
                    icon: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(saving ? 'جاري الحفظ...' : 'حفظ التعديلات'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _editRow({
    required String title,
    required String value,
    required IconData icon,
    required TextEditingController controller,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: theme.colorScheme.primary),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        const SizedBox(width: 12),

        if (editing)
          SizedBox(
            width: 180,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          )
        else
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
