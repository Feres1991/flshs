import 'package:flutter/material.dart';

class CircularNetworkImage extends StatelessWidget {
  final String? url;
  final double size;
  final VoidCallback? onEdit;
  final BoxFit fit;

  const CircularNetworkImage(this.url, {super.key, this.size = 60, this.fit = BoxFit.cover, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Circular image container
        _imgContainer(),

        // Optional edit icon overlay
        if (onEdit != null) _editIcon(),
      ],
    );
  }

  Widget _theImage() {
    final loader = CircularProgressIndicator(color: Colors.white, strokeWidth: 2);

    return Image.network(
      url!,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (_, child, progress) => (progress == null) ? child : loader,
      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
    );
  }

  Widget _imgContainer() {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE5E7EB)),
      child: ClipOval(child: url != null && url!.isNotEmpty ? _theImage() : const Icon(Icons.image_outlined, color: Colors.grey)),
    );
  }

  Widget _editIcon() {
    return Positioned(
      bottom: 8,
      right: 8,
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          child: const Icon(Icons.camera_alt, size: 16, color: Colors.black54),
        ),
      ),
    );
  }
}
