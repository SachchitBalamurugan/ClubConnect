// import 'package:madira/cores/consts/consts.dart';

// final ImagePicker picker = ImagePicker();

// /// Picks image from gallery and updates provider
// Future<void> pickImageFromGallery(BuildContext context, WidgetRef ref) async {
//   try {
//     final x = await picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 85,
//       maxWidth: 1600,
//     );
//     if (x != null) {
//       ref.read(imageFileProvider.notifier).state = File(x.path);
//     }
//   } on PlatformException catch (e) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Camera unavailable (${e.code}). Opening gallery...'),
//       ),
//     );
//     final g = await picker.pickImage(source: ImageSource.gallery);
//     if (g != null) {
//       ref.read(imageFileProvider.notifier).state = File(g.path);
//     }
//   }
// }

// /// Upload new image to Supabase storage
// Future<String?> uploadImageToSupabase({
//   required String userId,
//   required String category,
//   required BuildContext context,
//   required WidgetRef ref,
// }) async {
//   final imageFile = ref.read(imageFileProvider);
//   if (imageFile == null) return null;

//   try {
//     final client = Supabase.instance.client;
//     final ext = imageFile.path.split('.').last.toLowerCase();
//     final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';

//     // ✅ Generate upload path
//     final filePath = '$category/$userId/$fileName';
//     print('📂 Uploading to $filePath');

//     await client.storage
//         .from('images')
//         .upload(
//           filePath,
//           imageFile,
//           fileOptions: FileOptions(contentType: 'image/$ext', upsert: true),
//         );

//     // ✅ Create signed URL (10 years)
//     final signedUrl = await client.storage
//         .from('images')
//         .createSignedUrl(filePath, 60 * 60 * 24 * 365 * 10);

//     print('✅ Signed URL created: $signedUrl');
//     return signedUrl;
//   } catch (e) {
//     print('❌ Error uploading image: $e');
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text('Failed to upload image: $e')));
//     return null;
//   }
// }

// /// ✅ Update existing image (replace old one)
// Future<String?> updateImageInSupabase({
//   required String existingPath, // e.g. 'profilePics/user123/oldimage.jpg'
//   required BuildContext context,
//   required WidgetRef ref,
// }) async {
//   final imageFile = ref.read(imageFileProvider);
//   if (imageFile == null) return null;

//   try {
//     final client = Supabase.instance.client;
//     final ext = imageFile.path.split('.').last.toLowerCase();

//     print('♻️ Updating image at: $existingPath');

//     // ⚡ Overwrite the existing file
//     await client.storage
//         .from('images')
//         .upload(
//           existingPath,
//           imageFile,
//           fileOptions: FileOptions(contentType: 'image/$ext', upsert: true),
//         );

//     // ✅ Generate new signed URL (valid for 7 days)
//     final signedUrl = await client.storage
//         .from('images')
//         .createSignedUrl(existingPath, 60 * 60 * 24 * 7);

//     print('✅ Image updated successfully. New signed URL: $signedUrl');
//     return signedUrl;
//   } catch (e) {
//     print('❌ Error updating image: $e');
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text('Failed to update image: $e')));
//     return null;
//   }
// }

// String? extractSupabaseFilePath(String? signedUrl) {
//   if (signedUrl == null || signedUrl.isEmpty) return null;

//   try {
//     final uri = Uri.parse(signedUrl);
//     final segments = uri.pathSegments;

//     // Find the index of "sign"
//     final signIndex = segments.indexOf('sign');

//     if (signIndex != -1 && signIndex + 1 < segments.length) {
//       // Get all path parts after 'sign'
//       final pathAfterSign = segments.sublist(signIndex + 1).join('/');

//       // Remove the bucket name prefix ("images/") if needed later
//       // But in your case you should keep "inventory/..." since "images" is the bucket
//       return pathAfterSign; // ✅ gives inventory/753f794b.../1762019.jpg
//     }

//     return null;
//   } catch (e) {
//     print('❌ Error extracting file path: $e');
//     return null;
//   }
// }
