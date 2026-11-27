import 'package:website_controller/core/widgets/extended_input_widget.dart';
import 'package:website_controller/core/widgets/input_widget.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_item_input.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/views/widget/product_image.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class WebCreateItemScreenBody extends StatefulWidget {
  const WebCreateItemScreenBody({super.key});

  @override
  State<WebCreateItemScreenBody> createState() =>
      _WebCreateItemScreenBodyState();
}

class _WebCreateItemScreenBodyState extends State<WebCreateItemScreenBody> {
  final _formKey = GlobalKey<FormState>();

  // ============================================================
  // PRODUCT ID
  //
  // Generate it BEFORE uploading images.
  //
  // The same ID will be used for:
  //
  // product_images/{productId}/...
  //
  // and:
  //
  // products.id
  // ============================================================

  late final String _productId;

  // ============================================================
  // IMAGES
  // ============================================================

  String _imageUrl = '';

  List<String> _imagesUrl = [];

  // ============================================================
  // LOADING
  // ============================================================

  bool _isSubmitting = false;
  bool _isUploadingMainImage = false;
  bool _isUploadingAdditionalImages = false;

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController detailsController = TextEditingController();

  final List<WebItemInputModel> webItemInputModelList = [
    WebItemInputModel(
      controller: TextEditingController(),
      label: 'Product name',
      key: 'productName',
      isRequired: true,
    ),
    WebItemInputModel(
      controller: TextEditingController(),
      label: 'Size',
      key: 'size',
    ),
    WebItemInputModel(
      controller: TextEditingController(),
      label: 'Thickness',
      key: 'thickness',
    ),
    WebItemInputModel(
      controller: TextEditingController(),
      label: 'Count Per One',
      key: 'countPerOne',
    ),
  ];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    // Generate product ID once.
    //
    // DO NOT generate another ID inside _submit().
    _productId = const Uuid().v4();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    for (final field in webItemInputModelList) {
      field.controller.dispose();
    }

    detailsController.dispose();

    super.dispose();
  }

  // ============================================================
  // GET FIELD VALUE
  // ============================================================

  String? valueOf(String key) {
    final controller = webItemInputModelList
        .firstWhere((e) => e.key == key)
        .controller;

    final text = controller.text.trim();

    return text.isEmpty ? null : text;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is! WebCategoryModel) {
      return const Center(
        child: Text('Select a category to create a product.'),
      );
    }
    final category = arguments;

    return BlocListener<WebsiteProductCubit, WebsiteProductState>(
      listener: (context, state) {
        // ========================================================
        // PRODUCT INSERTED
        // ========================================================

        if (state is WebsiteProductInserted) {
          if (!mounted) return;
          Navigator.pop(context);
        }

        // ========================================================
        // MAIN IMAGE UPLOADED
        // ========================================================

        if (state is WebsiteProductImageUploaded) {
          if (!mounted) return;

          setState(() {
            _imageUrl = state.imagePath;
            _isUploadingMainImage = false;
          });

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Main image uploaded')));
        }

        // ========================================================
        // ADDITIONAL IMAGES UPLOADED
        // ========================================================

        if (state is WebsiteProductImagesUploaded) {
          if (!mounted) return;

          setState(() {
            _imagesUrl = List<String>.from(state.imagePaths);

            _isUploadingAdditionalImages = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Additional images uploaded')),
          );
        }

        // ========================================================
        // FAILURE
        // ========================================================

        if (state is WebsiteProductFailure) {
          if (!mounted) return;

          setState(() {
            _isSubmitting = false;
            _isUploadingMainImage = false;
            _isUploadingAdditionalImages = false;
          });

          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure.errMessage)));
        }
      },

      // ========================================================
      // SCREEN
      // ========================================================
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // ==================================================
                // INPUT FIELDS
                // ==================================================
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: webItemInputModelList.length,
                  itemBuilder: (context, index) {
                    final field = webItemInputModelList[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InputFeild(
                        controller: field.controller,
                        label: field.label,
                        validator: (value) {
                          if (field.isRequired &&
                              (value == null || value.trim().isEmpty)) {
                            return '${field.label} is required';
                          }

                          return null;
                        },
                      ),
                    );
                  },
                ),

                // ==================================================
                // DETAILS
                // ==================================================
                ExtendedInputWidget(
                  controller: detailsController,
                  label: 'details',
                  required: false,
                ),

                const SizedBox(height: 20),

                // ==================================================
                // MAIN IMAGE
                // ==================================================
                if (_imageUrl.isNotEmpty) ProductImage(imageUrl: _imageUrl),

                // ==================================================
                // ADDITIONAL IMAGES
                // ==================================================
                if (_imagesUrl.isNotEmpty) ProductImages(imageUrls: _imagesUrl),

                const SizedBox(height: 12),

                // ==================================================
                // UPLOAD MAIN IMAGE
                // ==================================================
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isUploadingMainImage ? null : _uploadMainImage,
                    icon: _isUploadingMainImage
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.image_outlined),
                    label: Text(
                      _isUploadingMainImage
                          ? 'Uploading...'
                          : 'Upload Main Image',
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ==================================================
                // UPLOAD ADDITIONAL IMAGES
                // ==================================================
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isUploadingAdditionalImages
                        ? null
                        : _uploadAdditionalImages,
                    icon: _isUploadingAdditionalImages
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      _isUploadingAdditionalImages
                          ? 'Uploading...'
                          : 'Upload More Images',
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ==================================================
                // SAVE
                // ==================================================
                Align(
                  alignment: Alignment.center,
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          onPressed: () => _submit(context, category),
                          icon: const Icon(Icons.save),
                          label: const Text('Save'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // UPLOAD MAIN IMAGE
  // ============================================================

  Future<void> _uploadMainImage() async {
    final productName = valueOf('productName');

    if (productName == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Product name is required')));

      return;
    }

    setState(() {
      _isUploadingMainImage = true;
    });

    await context.read<WebsiteProductCubit>().uploadProductImage(
      productId: _productId,
      productName: productName,
    );
  }

  // ============================================================
  // UPLOAD ADDITIONAL IMAGES
  // ============================================================

  Future<void> _uploadAdditionalImages() async {
    final productName = valueOf('productName');

    if (productName == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Product name is required')));

      return;
    }

    setState(() {
      _isUploadingAdditionalImages = true;
    });

    await context.read<WebsiteProductCubit>().uploadProductImages(
      productId: _productId,
      productName: productName,
    );
  }

  // ============================================================
  // SUBMIT
  // ============================================================

  Future<void> _submit(BuildContext context, WebCategoryModel category) async {
    // ==========================================================
    // VALIDATE FORM
    // ==========================================================

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ==========================================================
    // MAIN IMAGE REQUIRED
    // ==========================================================

    if (_imageUrl.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Main image is required')));

      return;
    }

    // ==========================================================
    // SUBMITTING
    // ==========================================================

    setState(() {
      _isSubmitting = true;
    });

    // ==========================================================
    // ALL IMAGES
    // ==========================================================

    final List<String> allImages = [_imageUrl, ..._imagesUrl];

    // ==========================================================
    // PRODUCT
    // ==========================================================

    final product = WebProductModel(
      // IMPORTANT:
      //
      // Use the SAME ID that was used for image uploads.
      id: _productId,

      productName: valueOf('productName')!,

      categoryId: category.categoryId,

      // Main image
      imgURl: _imageUrl,

      // Main + additional images
      imagesList: allImages,

      details: detailsController.text.trim(),

      size: valueOf('size'),

      thickness: valueOf('thickness'),

      countPerOne: valueOf('countPerOne'),
    );

    // ==========================================================
    // INSERT
    // ==========================================================

    setState(() => _isSubmitting = true);

    await context.read<WebsiteProductCubit>().insert(product);

    // Navigation and error handling are driven by BlocListener above.
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }
}
