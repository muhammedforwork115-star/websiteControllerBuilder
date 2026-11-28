import 'package:material_ui/material_ui.dart';
import 'package:website_controller/generated/l10n.dart';

class DeleteDialogWidget extends StatelessWidget {
  final String id;
  final Future<void> Function() deleteFunction;

  const DeleteDialogWidget({
    super.key,
    required this.id,
    required this.deleteFunction,
  });
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            Center(
              child: Text(
                "${S.of(context).areYouSure}?",
                style: const TextStyle(fontSize: 18),
                textAlign: .center,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisSize: .max,
              crossAxisAlignment: .center,
              mainAxisAlignment: .center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 179, 34, 34),
                  ),
                  onPressed: () async {
                    await deleteFunction();
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  child: Text(S.of(context).delete),
                ),
                const SizedBox(width: 15),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(S.of(context).cancel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
