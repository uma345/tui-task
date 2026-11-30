// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DestinationImage extends StatelessWidget {
  const DestinationImage(this.image, {super.key});

  final Uri? image;

  @override
  Widget build(BuildContext context) {
    final url = image;
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.secondaryContainer,
      child: Center(
        child: Icon(
          Icons.landscape_outlined,
          size: 42,
          color: colors.onSecondaryContainer,
        ),
      ),
    );
    const loading = Center(
      child: SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );

    return ExcludeSemantics(
      child: SizedBox.expand(
        child: switch (url) {
          null => placeholder,
          _ when url.path.toLowerCase().endsWith('.svg') => SvgPicture.network(
            url.toString(),
            fit: BoxFit.cover,
            placeholderBuilder: (_) => loading,
            errorBuilder: (_, _, _) => placeholder,
          ),
          _ => Image.network(
            url.toString(),
            fit: BoxFit.cover,
            frameBuilder: (_, child, frame, synchronous) =>
                frame != null || synchronous ? child : loading,
            errorBuilder: (_, _, _) => placeholder,
          ),
        },
      ),
    );
  }
}
