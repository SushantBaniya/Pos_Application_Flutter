import 'package:drift/drift.dart';

import 'tables/product_table.dart';

import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'dart:io';

part 'app_database.g.dart';

@DriftDatabase(tables: [Products])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(products, products.imageUrl);
        await migrator.addColumn(products, products.imagePublicId);
        await customStatement(
          'UPDATE products SET image_url = product_image '
          'WHERE image_url IS NULL',
        );
      }
    },
  );
}

LazyDatabase _openConnection() {
  // lazy database connection to ensure the database is only opened when needed or first accessed, improving performance and resource usage.
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory(); // Get the application documents directory to store the database file
    final file = File(p.join(dbFolder.path, 'pasale.db')); // Create a file path for the database file named 'pasale.db' in the application documents directory
    return NativeDatabase(file); // Create a NativeDatabase instance using the file path, which will be used to interact with the database
  });
}
