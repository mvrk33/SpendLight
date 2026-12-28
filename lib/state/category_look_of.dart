import '../data/db/app_database.dart';
import '../ui/category_look.dart';

extension CategoryLookOf on CategoryRow {
  CategoryLook get look =>
      (name: name, icon: icon, builtIn: builtIn, bucket: bucket);
}
