import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_school/utils/image.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final VoidCallback? onEdit;

  const UserAvatar({super.key, required this.imageUrl, this.size = 150, this.onEdit});


  @override
  Widget build(BuildContext context) {
    // final avatar = ClipOval(
    //   child: FadeInImage(
    //     image: NetworkImage(imageUrl ?? ""),
    //     placeholder: const AssetImage(avatarPlaceholder),
    //     imageErrorBuilder: (_, __, ___) => Image.asset(avatarPlaceholder, width: size, height: size, fit: BoxFit.cover),
    //     fit: BoxFit.cover,
    //     width: size,
    //     height: size,
    //   ),
    // );

    // final loader = CircularProgressIndicator(color: Colors.white, strokeWidth: 2);

    final avatar = ClipOval(
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover, 
              errorBuilder: (_, __, ___) => _buildSvgPlaceholder(),
              loadingBuilder: (context, child, loadingProgress) => (loadingProgress == null) ? child : _buildSvgPlaceholder(),
            )
          : _buildSvgPlaceholder(),
    );

    return GestureDetector(
      onTap: onEdit,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [avatar, if (onEdit != null) Img.icon(IconPath.edit, size: 18)],
      ),
    );
  }

  Widget _buildSvgPlaceholder() {
    return SvgPicture.asset(
      IconPath.avatarPlaceholder,
      width: size,
      height: size,
      fit: BoxFit.cover,
    );
  }
}
