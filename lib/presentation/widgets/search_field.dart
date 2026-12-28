import 'package:material_ui/material_ui.dart';

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: onChanged,
        decoration: const InputDecoration(
          hintText: 'Трак код, утас', prefixIcon: Icon(Icons.search), border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
