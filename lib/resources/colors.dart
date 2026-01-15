import 'package:flutter/material.dart';

class AppColors {
  // New Design Palette
  static const backgroundColor = Color(0xFFFFF6F2);
  static const primaryTeal = Color(0xFF4FB28C);
  static const darkText = Color(0xFF202B36);
  static const mutedText = Color(0xFF757575);
  static const logoOrange = Color(0xFFE86D2A);
  static const logoTeal = Color(0xFF87B1A5);
  static const cardColor = Color(0xFFFFFFFF);
  static const onboardingCard = Color(0xFFBF6741);
  static const illustrationBackground = Color(0xFF81391A);
  static const inputSideColor = Color(0xFFE2E8F0);
  static const buttonDisabled = Color(0xFFE7E0D9);

  // Dashboard Specific
  static const softPink = Color(0xFFFFB5B5);
  static const softOrange = Color(0xFFFFD1A9);
  static const softGreen = Color(0xFFCCF2E4);
  static const softBlue = Color(0xFFB5D4FF);
  static const girlPink = Color(0xFFFF69B4);
  static const boyBlue = Color(0xFF4169E1);

  // Legacy/Default Colors
  static const darkBlue = Color(0xFF006400);
  static const lightBlue = Color(0xFF94cafc);
  static const blue = Color(0xFF0000FF);
  static const cyan = Color(0xFF00FFFF);
  static const yellow = Color(0xFFFFFF00);
  static const orange = Color(0xFFFFA500);
  static const fertilebutton = Color(0xFF4CAF8C);
  static const red = Color(0xFFFF0000);
  static const maroon = Color(0xFF800000);
  static const headertext = Color(0xFF1F2937);
  static const green = Color(0xFF00FF00);
  static const darkGreen = Color(0xFF006400);
  static const lemon = Color(0xFFfff700);
  static const amber = Color(0xFFFFBF00);
  static const ontextcolor = Color(0xFF4B5563);
  static const pink = Color(0xFFFFC0CB);
  static const brightPink = Color(0xFFFC0FC0);
  static const ruby = Color(0xFFE0115F);
  static const magenta = Color(0xFFFF0090);
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);
  static const grey = Color(0xFF808080);
  static const lightGrey = Color(0xFFD3D3D3);
  static const darkGrey = Color.fromARGB(255, 49, 48, 48);
  static const brown = Color(0xFF964B00);
  static const purple = Color(0xFF800080);
  static const gold = Color(0xFFFFD700);
  static const silver = Color(0xFFC0C0C0);
}

promptUser(
  BuildContext context,
  String title,
  String comment,
  void Function() callback,
) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(comment),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () {
              callback();
              Navigator.pop(context);
            },
            child: const Text("Yes"),
          ),
        ],
      );
    },
  );
}

class AppPhotoBottomSheet {
  static void bottomSheetBuilder(Widget bottomSheetView, BuildContext context) {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      context: context,
      builder: (context) => bottomSheetView,
    );
  }
}

// class AppImagePicker extends StatelessWidget {
//   const AppImagePicker({super.key, required this.changeEvent});
//   final String changeEvent;

//   @override
//   Widget build(BuildContext context) {
//     return BaseView<GalleryViewModel>(
//         onModelReady: (model) {},
//         builder: (ctx, model, child) => SafeArea(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: <Widget>[
//                   ListTile(
//                     leading: const Icon(Icons.photo_library),
//                     title: const Text('Gallery'),
//                     onTap: () async {
//                       Navigator.pop(ctx);
//                       // Pick front photo from gallery
//                       model.getFromGallery(context, changeEvent);
//                     },
//                   ),
//                   ListTile(
//                     leading: const Icon(Icons.photo_camera),
//                     title: const Text('Camera'),
//                     onTap: () async {
//                       Navigator.pop(ctx);
//                       // Pick front photo from camera
//                       model.getFromCamera(context, changeEvent);
//                     },
//                   ),
//                 ],
//               ),
//             ));
//   }
// }
