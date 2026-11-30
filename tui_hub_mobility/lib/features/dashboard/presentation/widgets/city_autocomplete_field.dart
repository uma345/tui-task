import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class CityAutocompleteField extends StatefulWidget {
  const CityAutocompleteField({
    required this.cities,
    required this.selected,
    required this.label,
    required this.icon,
    required this.onSelected,
    super.key,
  });

  final List<String> cities;
  final String? selected;
  final String label;
  final IconData icon;
  final ValueChanged<String?> onSelected;

  @override
  State<CityAutocompleteField> createState() => _CityAutocompleteFieldState();
}

class _CityAutocompleteFieldState extends State<CityAutocompleteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.selected,
  );
  final _focusNode = FocusNode();
  int _optionsVersion = 0;

  @override
  void didUpdateWidget(CityAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Autocomplete caches its options until the text changes.
    if (!listEquals(oldWidget.cities, widget.cities)) _optionsVersion++;

    if (oldWidget.selected == widget.selected) return;
    final selected = widget.selected;
    if (selected != null && _controller.text != selected) {
      _controller.value = TextEditingValue(
        text: selected,
        selection: TextSelection.collapsed(offset: selected.length),
      );
    } else if (selected == null && _controller.text == oldWidget.selected) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      key: ValueKey(_optionsVersion),
      textEditingController: _controller,
      focusNode: _focusNode,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        return widget.cities.where(
          (city) => city.toLowerCase().contains(query),
        );
      },
      onSelected: (city) => widget.onSelected(city),
      fieldViewBuilder: (context, controller, focusNode, submit) => TextField(
        controller: controller,
        focusNode: focusNode,
        onSubmitted: (_) => submit(),
        onChanged: (value) {
          if (widget.selected != null && value != widget.selected) {
            widget.onSelected(null);
          }
        },
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: Icon(widget.icon),
        ),
      ),
    );
  }
}
