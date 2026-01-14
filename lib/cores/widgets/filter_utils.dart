// /// Generic filter + sort function
// List<T> filterAndSortData<T>({
//   required List<T> data,
//   required String searchText,
//   required String? selectedCategoryId,
//   required String selectedSort,
//   required String Function(T) getName, // for search
//   String? Function(T)? getCategoryId, // for category
//   int? Function(T)? getQuantity, // for sorting by quantity
//   double? Function(T)? balanceDue,
//   bool? Function(T)? isPaid,
//   bool? Function(T)? isActive,
//   double? Function(T)? getPrice, // for sorting by quantity

//   DateTime? Function(T)? getCreatedAt, // for sorting by latest
// }) {
//   final search = searchText.trim().toLowerCase();

//   // 🔎 Filtering
//   final filtered = data.where((item) {
//     final name = getName(item).toLowerCase();
//     final matchesSearch = name.contains(search);
//     final matchesCategory =
//         selectedCategoryId == null ||
//         (getCategoryId != null && getCategoryId(item) == selectedCategoryId);

//     // Payment logic
//     if (selectedSort == 'payment_due') {
//       final due = balanceDue?.call(item) ?? 0.0;
//       final paid = isPaid?.call(item) ?? false;
//       // Show if not paid or still has due
//       return matchesSearch && matchesCategory && (!paid || due > 0);
//     }
//     if (selectedSort == 'payment_received') {
//       final due = balanceDue?.call(item) ?? 0.0;
//       final paid = isPaid?.call(item) ?? false;
//       // Show only if fully paid and no due
//       return matchesSearch && matchesCategory && (paid && due == 0);
//     }

//     // Active/inactive logic
//     if (selectedSort == 'active') {
//       final active = isActive?.call(item) ?? false;
//       // debug print
//       print('ACTIVE FILTER: ${getName(item)} isActive=$active');
//       return matchesSearch && matchesCategory && active;
//     }
//     if (selectedSort == 'inactive') {
//       final active = isActive?.call(item) ?? false;
//       // debug print
//        print('INACTIVE FILTER: ${getName(item)} isActive=$active');
//       return matchesSearch && matchesCategory && !active;
//     }

//     return matchesSearch && matchesCategory;
//   }).toList();

//   // ↕ Sorting
//   filtered.sort((a, b) {
//     switch (selectedSort) {
//       case "latest":
//         final dateA =
//             getCreatedAt?.call(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
//         final dateB =
//             getCreatedAt?.call(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
//         return dateB.compareTo(dateA); // newest first
//       case "q_price_high":
//         final qa = getPrice?.call(a) ?? 0.0;
//         final qb = getPrice?.call(b) ?? 0.0;
//         return qb.compareTo(qa);
//       case "q_price_low":
//         final qa = getPrice?.call(a) ?? 0.0;
//         final qb = getPrice?.call(b) ?? 0.0;
//         return qa.compareTo(qb);
//       case "q_high":
//         final qa = getQuantity?.call(a) ?? 0;
//         final qb = getQuantity?.call(b) ?? 0;
//         return qb.compareTo(qa);
//       case "q_low":
//         final qa = getQuantity?.call(a) ?? 0;
//         final qb = getQuantity?.call(b) ?? 0;
//         return qa.compareTo(qb);
//       case "a_z":
//         return getName(a).compareTo(getName(b));
//       case "z_a":
//         return getName(b).compareTo(getName(a));

//       case 'active':
//         final activeA = isActive?.call(a) ?? false;
//         final activeB = isActive?.call(b) ?? false;
//         return activeB.toString().compareTo(activeA.toString());

//       case 'inactive':
//         final activeA = isActive?.call(a) ?? false;
//         final activeB = isActive?.call(b) ?? false;
//         return activeA.toString().compareTo(activeB.toString());

//       case 'payment_due':
//         final balanceA = balanceDue?.call(a) ?? 0.0;
//         final balanceB = balanceDue?.call(b) ?? 0.0;
//         return balanceB.compareTo(balanceA); // highest due first

//       case 'payment_received':
//         final dateA =
//             getCreatedAt?.call(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
//         final dateB =
//             getCreatedAt?.call(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
//         return dateB.compareTo(dateA); // newest first

//       default:
//         return 0;
//     }
//   });

//   return filtered;
// }
