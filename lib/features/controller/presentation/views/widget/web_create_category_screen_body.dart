import 'package:cached_network_image/cached_network_image.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/widgets/input_widget.dart';
import 'package:uuid/uuid.dart';

class WebCreateCategoryScreenBody extends StatefulWidget {
  const WebCreateCategoryScreenBody({super.key});

  @override
  State<WebCreateCategoryScreenBody> createState() =>
      _WebCreateCategoryScreenBodyState();
}

class _WebCreateCategoryScreenBodyState
    extends State<WebCreateCategoryScreenBody> {
  final TextEditingController _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _imageUrl = '';
  bool _isSubmitting = false;
  bool _isUploadingImage = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WebsiteCategoryCubit, WebsiteCategoryState>(
      listener: (context, state) {
        if (state is WebsiteCategoryLoading) {
          // Upload in progress — button is disabled via _isUploadingImage.
        }
        if (state is WebsiteCategoryImageUploaded) {
          setState(() {
            _imageUrl = state.imagePath;
            _isUploadingImage = false;
          });
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Image uploaded')));
        }
        if (state is WebsiteCategoryFailure) {
          setState(() {
            _isSubmitting = false;
            _isUploadingImage = false;
          });
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure.errMessage)));
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              InputFeild(controller: _nameController, label: 'Category name'),

              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: _isUploadingImage
                    ? null
                    : () {
                        setState(() => _isUploadingImage = true);
                        context
                            .read<WebsiteCategoryCubit>()
                            .uploadCategoryImage();
                      },
                child: _isUploadingImage
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Upload Image'),
              ),
              if (_imageUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: const .all(.circular(20)),
                    child: CachedNetworkImage(imageUrl: _imageUrl),
                  ),
                ),
              const Spacer(),

              Align(
                alignment: Alignment.center,
                child: _isSubmitting
                    ? const CircularProgressIndicator()
                    : TextButton(
                        onPressed: _submit,
                        child: const Text('Save & Continue'),
                      ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isSubmitting = true);

    final category = WebCategoryModel(
      categoryId: const Uuid().v4(),
      categoryName: _nameController.text.trim(),
      imgURl: _imageUrl,
    );

    if (!mounted) return;
    await context.read<WebsiteCategoryCubit>().insert(category);

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pop(context);
  }
}
