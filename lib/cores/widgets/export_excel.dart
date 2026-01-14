// import 'package:excel/excel.dart';
// import 'dart:io';
// import 'package:path_provider/path_provider.dart';

// Future<void> exportToExcel(List<Map<String, dynamic>> data) async {
//   final excel = Excel.createExcel();
//   final sheet = excel['Sheet1'];

//   // Add headers (convert to TextCellValue)
//   sheet.appendRow(data.first.keys.map((e) => TextCellValue(e)).toList());

//   // Add data rows (convert each value properly)
//   for (var row in data) {
//     sheet.appendRow(
//       row.values.map<CellValue?>((value) {
//         if (value is num) {
//           return DoubleCellValue(value.toDouble());
//         } else {
//           return TextCellValue(value.toString());
//         }
//       }).toList(),
//     );
//   }

//   // Save file
//   final dir = await getExternalStorageDirectory();
//   final path = "${dir!.path}/report.xlsx";
//   final fileBytes = excel.encode();
//   if (fileBytes != null) {
//     File(path)
//       ..createSync(recursive: true)
//       ..writeAsBytesSync(fileBytes);
//   }
// }
