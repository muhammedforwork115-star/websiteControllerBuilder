import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';

class WebUpdateImageScreen extends StatefulWidget {
  const WebUpdateImageScreen({super.key});

  static const String id = "WebUpdateImageScreen";

  @override
  State<WebUpdateImageScreen> createState() => _WebUpdateImageScreenState();
}

class _WebUpdateImageScreenState extends State<WebUpdateImageScreen> {
  late WebProductModel product;
  late List<String> images;

  final Set<String> _selectedImages = {};

  bool _initialized = false;
  bool _isAddingImages = false;
  bool _isDeletingImages = false;
  bool _isUpdatingMainImage = false;

  // ============================================================
  // POP WITH UPDATED PRODUCT
  // ============================================================

  void _popWithResult() {
    Navigator.of(context).pop(product);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Only initialize from route arguments once.
    // On subsequent calls (e.g. popping back from a child route),
    // we keep the in-memory images list which may have been updated
    // by upload/delete operations.
    if (_initialized) return;
    _initialized = true;

    product = ModalRoute.of(context)!.settings.arguments as WebProductModel;

    images = List<String>.from(product.imagesList ?? []);

    // For old products where imagesList is empty.
    if (images.isEmpty && product.imgURl.isNotEmpty) {
      images.add(product.imgURl);
    }
  }

  // ============================================================
  // SELECT / UNSELECT IMAGE
  // ============================================================

  void _toggleImageSelection(String imageUrl) {
    setState(() {
      if (_selectedImages.contains(imageUrl)) {
        _selectedImages.remove(imageUrl);
      } else {
        _selectedImages.add(imageUrl);
      }
    });
  }

  // ============================================================
  // SELECT ALL
  // ============================================================

  void _selectAll() {
    setState(() {
      _selectedImages
        ..clear()
        ..addAll(images);
    });
  }

  // ============================================================
  // CLEAR SELECTION
  // ============================================================

  void _clearSelection() {
    setState(() {
      _selectedImages.clear();
    });
  }

  // ============================================================
  // SET AS MAIN IMAGE
  // ============================================================

  Future<void> _setAsMainImage() async {
    if (_selectedImages.length != 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select exactly one image')));

      return;
    }

    final imageUrl = _selectedImages.first;

    setState(() {
      _isUpdatingMainImage = true;
    });

    await context.read<WebsiteProductCubit>().updateProductImageUrl(
      productId: product.id,
      imageUrl: imageUrl,
    );
  }

  // ============================================================
  // DELETE SELECTED
  // ============================================================

  void _deleteSelectedImages() {
    if (_selectedImages.isEmpty) {
      return;
    }

    final selectedImages = _selectedImages.toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete images?'),
          content: Text(
            'Are you sure you want to delete '
            '${selectedImages.length} image'
            '${selectedImages.length == 1 ? '' : 's'}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(dialogContext);

                setState(() {
                  _isDeletingImages = true;
                });

                context.read<WebsiteProductCubit>().deleteImages(
                  selectedImages,
                  product.id,
                  product.productName,
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // ADD IMAGES
  // ============================================================

  void _addImages() {
    if (_isAddingImages) {
      return;
    }

    setState(() {
      _isAddingImages = true;
    });

    context.read<WebsiteProductCubit>().addProductImages(
      product.id,
      product.productName,
    );
  }

  // ============================================================
  // TEMPORARY:
  // CREATE BUCKET + UPLOAD IMAGES
  // ============================================================

  void _createBucketAndUploadImages() {
    if (_isAddingImages) {
      return;
    }

    setState(() {
      _isAddingImages = true;
    });

    context.read<WebsiteProductCubit>().createBucketAndUploadImages(
      productName: product.productName,
      productId: product.id,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final hasSelection = _selectedImages.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _popWithResult();
      },
      child: BlocListener<WebsiteProductCubit, WebsiteProductState>(
        listener: (context, state) {
          // ========================================================
          // LOADING — disable all action buttons
          // ========================================================

          if (state is WebsiteProductLoading) {
            // Flags are reset by the specific success/failure states below.
            // Nothing to do here except let buttons stay disabled.
          }

          // ========================================================
          // IMAGES ADDED
          // ========================================================

          if (state is WebsiteProductImagesAdded) {
            if (!mounted) return;

            setState(() {
              images = List<String>.from(state.imagePaths);
              product = product.copyWith(imagesList: images);
              _selectedImages.clear();
              _isAddingImages = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Images added successfully')),
            );
          }

          // ========================================================
          // BUCKET + IMAGES UPLOADED
          // ========================================================

          if (state is WebsiteProductImagesUploaded) {
            if (!mounted) return;

            setState(() {
              images = List<String>.from(state.imagePaths);
              product = product.copyWith(imagesList: images);
              _selectedImages.clear();
              _isAddingImages = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Bucket created and images uploaded successfully',
                ),
              ),
            );
          }

          // ========================================================
          // IMAGES DELETED — use remaining URLs from state directly
          // ========================================================

          if (state is WebsiteProductImagesDeleted) {
            if (!mounted) return;

            setState(() {
              images = List<String>.from(state.imagePaths);
              product = product.copyWith(imagesList: images);
              _selectedImages.clear();
              _isDeletingImages = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Images deleted successfully')),
            );
          }

          // ========================================================
          // MAIN IMAGE UPDATED
          // ========================================================

          if (state is WebsiteProductImageUpdated) {
            if (!mounted) return;

            setState(() {
              product = state.product;
              _selectedImages.clear();
              _isUpdatingMainImage = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Main image updated successfully')),
            );
          }

          // ========================================================
          // FAILURE
          // ========================================================

          if (state is WebsiteProductFailure) {
            if (!mounted) return;

            setState(() {
              _isAddingImages = false;
              _isDeletingImages = false;
              _isUpdatingMainImage = false;
            });

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.failure.errMessage)));
          }
        },

        child: Scaffold(
          // ========================================================
          // APP BAR
          // ========================================================
          appBar: AppBar(
            title: Text(
              hasSelection
                  ? '${_selectedImages.length} selected'
                  : 'Update Product',
            ),

            // Prevent AppBar overflow by making actions horizontally
            // scrollable.
            actions: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width * 0.65,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ==========================================
                      // SELECT ALL / CLEAR
                      // ==========================================
                      if (images.isNotEmpty)
                        IconButton(
                          tooltip: hasSelection
                              ? 'Clear selection'
                              : 'Select all',
                          onPressed: hasSelection
                              ? _clearSelection
                              : _selectAll,
                          icon: Icon(
                            hasSelection ? Icons.deselect : Icons.select_all,
                          ),
                        ),

                      // ==========================================
                      // SET AS MAIN IMAGE
                      // ==========================================
                      if (hasSelection)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton.icon(
                            onPressed: _isUpdatingMainImage
                                ? null
                                : _setAsMainImage,
                            icon: _isUpdatingMainImage
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.image),
                            label: Text(
                              _isUpdatingMainImage
                                  ? 'Updating...'
                                  : 'Set as Main',
                            ),
                          ),
                        ),

                      // ==========================================
                      // DELETE SELECTED
                      // ==========================================
                      if (hasSelection)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: IconButton(
                            tooltip: 'Delete selected',
                            onPressed: _isDeletingImages
                                ? null
                                : _deleteSelectedImages,
                            icon: _isDeletingImages
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                          ),
                        ),

                      // ==========================================
                      // ADD IMAGES
                      // ==========================================
                      if (!hasSelection)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton.icon(
                            onPressed: _isAddingImages ? null : _addImages,
                            icon: _isAddingImages
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.add_photo_alternate_outlined,
                                  ),
                            label: Text(
                              _isAddingImages ? 'Adding...' : 'Add Images',
                            ),
                          ),
                        ),

                      // ==========================================
                      // CREATE BUCKET + UPLOAD
                      // ==========================================
                      if (!hasSelection)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _isAddingImages
                                ? null
                                : _createBucketAndUploadImages,
                            icon: _isAddingImages
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.cloud_upload),
                            label: Text(
                              _isAddingImages
                                  ? 'Uploading...'
                                  : 'Create Bucket + Upload',
                            ),
                          ),
                        ),

                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ========================================================
          // BODY
          // ========================================================
          body: images.isEmpty
              ? const Center(child: Text('No images'))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    itemCount: images.length,

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1,
                        ),

                    itemBuilder: (context, index) {
                      final imageUrl = images[index];

                      final isSelected = _selectedImages.contains(imageUrl);

                      final isMainImage = product.imgURl == imageUrl;

                      return GestureDetector(
                        onTap: () {
                          _toggleImageSelection(imageUrl);
                        },
                        onLongPress: () {
                          _toggleImageSelection(imageUrl);
                        },

                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              width: isSelected ? 3 : 0,
                            ),
                          ),

                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),

                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // ==================================
                                // IMAGE
                                // ==================================
                                Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,

                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }

                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      },

                                  errorBuilder: (context, error, stackTrace) {
                                    debugPrint('IMAGE ERROR: $imageUrl');

                                    return Container(
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 40,
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // ==================================
                                // SELECTED OVERLAY
                                // ==================================
                                if (isSelected)
                                  Container(
                                    color: Colors.black.withValues(alpha: 0.35),
                                  ),

                                // ==================================
                                // MAIN IMAGE BADGE
                                // ==================================
                                if (isMainImage)
                                  Positioned(
                                    left: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(
                                          alpha: 0.9,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.star,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Main',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                // ==================================
                                // CHECKBOX
                                // ==================================
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: 30,
                                    height: 30,

                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Colors.black.withValues(
                                              alpha: 0.45,
                                            ),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),

                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 20,
                                          )
                                        : null,
                                  ),
                                ),

                                // ==================================
                                // IMAGE NUMBER
                                // ==================================
                                Positioned(
                                  left: 8,
                                  bottom: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.55,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
