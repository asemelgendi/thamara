// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:http/http.dart' as http;
// import 'package:thamra/models/books_model.dart';

// class BookStorageService {
//   // Singleton instance
//   static final BookStorageService _instance = BookStorageService._internal();
//   factory BookStorageService() => _instance;
//   BookStorageService._internal();

//   Database? _database;

//   // Getter for the database instance
//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await initDB();
//     return _database!;
//   }

//   // Initialize the database
//   Future<Database> initDB() async {
//     Directory documentsDirectory = await getApplicationDocumentsDirectory();
//     final path = join(documentsDirectory.path, 'books.db');

//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: (db, version) async {
//         await db.execute('''
//           CREATE TABLE saved_books (
//             id INTEGER PRIMARY KEY,
//             title TEXT,
//             content TEXT,
//             cover TEXT,
//             categoryId INTEGER,
//             time TEXT,
//             pages TEXT,
//             author TEXT,
//             isPremium INTEGER,
//             tags TEXT,
//             keyPoints TEXT,
//             bookOverview TEXT,
//             aboutAuthor TEXT,
//             createdAt TEXT,
//             updatedAt TEXT
//           )
//         ''');
//       },
//     );
//   }

//   /// Helper function to download and save an image locally.
//   Future<String?> downloadAndSaveImage(String imageUrl) async {
//     try {
//       final response = await http.get(Uri.parse(imageUrl));
//       if (response.statusCode == 200) {
//         print('This is the response body: ${response.bodyBytes}');

//         Directory documentsDirectory = await getApplicationDocumentsDirectory();
//         print('Got the documents directory: ${documentsDirectory.path}');
//         // Create an "images" subdirectory
//         final imagesDir = Directory(join(documentsDirectory.path, 'images'));
//         print('Got the images directory: ${imagesDir.path}');
//         if (!(await imagesDir.exists())) {
//           print('The image directory does not exist, creating it...');
//           await imagesDir.create(recursive: true);
//         }

//         // Generate a unique file name using the current timestamp.
//         final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
//         final filePath = join(imagesDir.path, fileName);
//         final File file = File(filePath);
//         print('This is the file path: $filePath');
//         await file.writeAsBytes(response.bodyBytes);
//         return filePath;
//       } else {
//         print('Error downloading image: Status code ${response.statusCode}');
//         return null;
//       }
//     } catch (e) {
//       print('Error downloading image: $e');
//       return null;
//     }
//   }

//   /// Save a book to local storage.
//   Future<int> saveBook(BooksModel book) async {
//     EasyLoading.show(
//       status: 'Saving Book...',
//       maskType: EasyLoadingMaskType.black,
//       dismissOnTap: false,
//     );
//     try {
//       final db = await database;

//       // Check if the cover is a URL and download it if needed.
//       String? localCover;
//       if (book.image != null &&
//           book.image!.isNotEmpty &&
//           book.image!.startsWith('http')) {
//         localCover = await downloadAndSaveImage(book.image!);
//       } else {
//         localCover = await downloadAndSaveImage(
//             'https://plus.unsplash.com/premium_photo-1682308336208-7f3c19e6a96b?q=80&w=1992&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D');

//         localCover = book.image;
//       }

//       Map<String, dynamic> data = {
//         'id': book.id,
//         'title': book.title,
//         'content': book.content,
//         'cover': localCover,
//         'categoryId': book.categoryId,
//         'time': book.duration,
//         'pages': book.pages,
//         'author': book.author,
//         'isPremium': book.isPremium == true ? 1 : 0,
//         'tags': jsonEncode(book.tags),
//         'keyPoints': jsonEncode(book.keyPoints),
//         'bookOverview': book.bookOverview,
//         'aboutAuthor': book.aboutAuthor,
//         'createdAt': book.createdAt?.toIso8601String(),
//         'updatedAt': book.updatedAt?.toIso8601String(),
//       };

//       int result = await db.insert(
//         'saved_books',
//         data,
//         conflictAlgorithm: ConflictAlgorithm.replace,
//       );
//       EasyLoading.dismiss();
//       return result;
//     } catch (e) {
//       EasyLoading.dismiss();
//       print('Error saving book: $e');
//       rethrow; // Or return a special error code if desired.
//     }
//   }

//   /// Retrieve all saved books from local storage.
//   Future<List<BooksModel>> getSavedBooks() async {
//     try {
//       final db = await database;
//       final List<Map<String, dynamic>> maps = await db.query('saved_books');
//       print('This is the data im getting from the database: $maps');
//       return List.generate(maps.length, (i) {
//         // Decode tags safely
//         List<String>? decodedTags;
//         if (maps[i]['tags'] != null && maps[i]['tags'] != 'null') {
//           final tagsDecoded = jsonDecode(maps[i]['tags']);
//           if (tagsDecoded is List) {
//             decodedTags = List<String>.from(tagsDecoded);
//           }
//         }

//         // Decode keyPoints safely
//         List<String>? decodedKeyPoints;
//         if (maps[i]['keyPoints'] != null && maps[i]['keyPoints'] != 'null') {
//           final keyPointsDecoded = jsonDecode(maps[i]['keyPoints']);
//           if (keyPointsDecoded is List) {
//             decodedKeyPoints = List<String>.from(keyPointsDecoded);
//           }
//         }

//         return BooksModel(
//           id: maps[i]['id'],
//           title: maps[i]['title'],
//           content: maps[i]['content'],
//           image: maps[i]['cover'],
//           categoryId: maps[i]['categoryId'],
//           duration: maps[i]['time'],
//           pages: maps[i]['pages'],
//           author: maps[i]['author'],
//           isPremium: maps[i]['isPremium'] == 1,
//           tags: decodedTags,
//           keyPoints: decodedKeyPoints,
//           bookOverview: maps[i]['bookOverview'],
//           aboutAuthor: maps[i]['aboutAuthor'],
//           createdAt: maps[i]['createdAt'] != null
//               ? DateTime.parse(maps[i]['createdAt'])
//               : null,
//           updatedAt: maps[i]['updatedAt'] != null
//               ? DateTime.parse(maps[i]['updatedAt'])
//               : null,
//         );
//       });
//       // final List<BooksModel> books = List.generate(maps.length, (i) {
//       //   return BooksModel(
//       //     id: maps[i]['id'],
//       //     title: maps[i]['title'],
//       //     content: maps[i]['content'],
//       //     image: maps[i]['cover'],
//       //     categoryId: maps[i]['categoryId'],
//       //     duration: maps[i]['time'],
//       //     pages: maps[i]['pages'],
//       //     author: maps[i]['author'],
//       //     isPremium: maps[i]['isPremium'] == 1,
//       //     tags: maps[i]['tags'] != null
//       //         ? List<String>.from(jsonDecode(maps[i]['tags']))
//       //         : null,
//       //     keyPoints: maps[i]['keyPoints'] != null
//       //         ? List<String>.from(jsonDecode(maps[i]['keyPoints']))
//       //         : null,
//       //     bookOverview: maps[i]['bookOverview'],
//       //     aboutAuthor: maps[i]['aboutAuthor'],
//       //     createdAt: maps[i]['createdAt'] != null
//       //         ? DateTime.parse(maps[i]['createdAt'])
//       //         : null,
//       //     updatedAt: maps[i]['updatedAt'] != null
//       //         ? DateTime.parse(maps[i]['updatedAt'])
//       //         : null,
//       //   );
//       // });
//       // print(
//       //     'This is the length of the books in the service button: ${books.length}');
//       // return books;
//     } catch (e) {
//       print('Error retrieving saved books: $e');
//       return [];
//     }
//   }

//   /// Remove (unsave) a book by its id.
//   Future<int> unsaveBook(int bookId) async {
//     try {
//       final db = await database;
//       return await db.delete(
//         'saved_books',
//         where: 'id = ?',
//         whereArgs: [bookId],
//       );
//     } catch (e) {
//       print('Error unsaving book: $e');
//       return 0;
//     }
//   }

//   /// Check if a book with the given id is saved.
//   Future<bool> isBookSaved(int bookId) async {
//     try {
//       final db = await database;
//       final List<Map<String, dynamic>> maps = await db.query(
//         'saved_books',
//         where: 'id = ?',
//         whereArgs: [bookId],
//       );
//       return maps.isNotEmpty;
//     } catch (e) {
//       print('Error checking if book is saved: $e');
//       return false;
//     }
//   }
// }
import 'dart:convert';
import 'dart:io';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/models/user_model.dart'; // For BadgeModel

class BookStorageService {
  // Singleton instance.
  static final BookStorageService _instance = BookStorageService._internal();
  factory BookStorageService() => _instance;
  BookStorageService._internal();

  Database? _database;

  /// Getter for the database instance.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  /// Initialize the database with three separate tables:
  /// - `saved_books` for solo saved books.
  /// - `saved_bundles` for bundle metadata.
  /// - `saved_bundle_books` for books saved inside bundles.
  Future<Database> initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'books.db');

    return await openDatabase(
      path,
      version: 3, // bumped version for schema changes
      onCreate: (db, version) async {
        // Table for solo saved books.
        await db.execute('''
          CREATE TABLE saved_books (
            id INTEGER PRIMARY KEY,
            title TEXT,
            content TEXT,
            cover TEXT,
            categoryId INTEGER,
            time TEXT,
            pages TEXT,
            author TEXT,
            tags TEXT,
            keyPoints TEXT,
            bookOverview TEXT,
            aboutAuthor TEXT,
            createdAt TEXT,
            updatedAt TEXT,
            status TEXT
          )
        ''');

        // Table for saved bundles.
        await db.execute('''
          CREATE TABLE saved_bundles (
            id INTEGER PRIMARY KEY,
            name TEXT,
            image TEXT,
            description TEXT,
            badge TEXT,
            createdAt TEXT,
            updatedAt TEXT
          )
        ''');

        // Table for books that belong to a bundle.
        await db.execute('''
          CREATE TABLE saved_bundle_books (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            bundleId INTEGER,
            bookId INTEGER,
            title TEXT,
            content TEXT,
            cover TEXT,
            categoryId INTEGER,
            time TEXT,
            pages TEXT,
            author TEXT,
            tags TEXT,
            keyPoints TEXT,
            bookOverview TEXT,
            aboutAuthor TEXT,
            createdAt TEXT,
            updatedAt TEXT,
            status TEXT,
            FOREIGN KEY(bundleId) REFERENCES saved_bundles(id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Implement migration logic here if needed.
      },
    );
  }

  /// Helper function to download and save an image locally.
  Future<String?> downloadAndSaveImage(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        Directory documentsDirectory = await getApplicationDocumentsDirectory();
        final imagesDir = Directory(join(documentsDirectory.path, 'images'));
        if (!(await imagesDir.exists())) {
          await imagesDir.create(recursive: true);
        }
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final filePath = join(imagesDir.path, fileName);
        File file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return filePath;
      } else {
        print('Error downloading image: Status ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error downloading image: $e');
      return null;
    }
  }

  // ===========================================================================
  //                           SOLO BOOKS METHODS
  // ===========================================================================

  /// Save a solo book (that is, a saved book which is not part of a bundle)
  Future<int> saveSoloBook(BooksModel book) async {
    EasyLoading.show(
      status: 'Saving Solo Book...',
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    try {
      final db = await database;
      String? localCover;
      if (book.image != null &&
          book.image!.isNotEmpty &&
          book.image!.startsWith('http')) {
        localCover = await downloadAndSaveImage(book.image!);
      } else {
        localCover = book.image;
      }

      Map<String, dynamic> data = {
        'id': book.id,
        'title': book.title,
        'content': book.content,
        'cover': localCover,
        'categoryId': book.categoryId,
        'time': book.duration,
        'pages': book.pages,
        'author': book.author,
        // 'isPremium': book.isPremium ? 1 : 0,
        'tags': jsonEncode(book.tags),
        'keyPoints': jsonEncode(book.keyPoints),
        'bookOverview': book.bookOverview,
        'aboutAuthor': book.aboutAuthor,
        'createdAt': book.createdAt?.toIso8601String(),
        'updatedAt': book.updatedAt?.toIso8601String(),
        'status': book.status,
      };

      int result = await db.insert(
        'saved_books',
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      EasyLoading.dismiss();
      return result;
    } catch (e) {
      EasyLoading.dismiss();
      print('Error saving solo book: $e');
      rethrow;
    }
  }

  /// Retrieve all solo saved books.
  Future<List<BooksModel>> getSoloSavedBooks() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('saved_books');
      return List.generate(maps.length, (i) {
        // Safely decode tags.
        List<String>? decodedTags;
        if (maps[i]['tags'] != null && maps[i]['tags'] != 'null') {
          final tagsDecoded = jsonDecode(maps[i]['tags']);
          if (tagsDecoded is List) {
            decodedTags = List<String>.from(tagsDecoded);
          }
        }
        // Safely decode keyPoints.
        List<String>? decodedKeyPoints;
        if (maps[i]['keyPoints'] != null && maps[i]['keyPoints'] != 'null') {
          final keyPointsDecoded = jsonDecode(maps[i]['keyPoints']);
          if (keyPointsDecoded is List) {
            decodedKeyPoints = List<String>.from(keyPointsDecoded);
          }
        }

        return BooksModel(
          id: maps[i]['id'],
          title: maps[i]['title'],
          content: maps[i]['content'],
          image: maps[i]['cover'],
          categoryId: maps[i]['categoryId'],
          duration: maps[i]['time'],
          pages: maps[i]['pages'],
          author: maps[i]['author'],
          isPremium: maps[i]['isPremium'] == 1,
          tags: decodedTags,
          keyPoints: decodedKeyPoints,
          bookOverview: maps[i]['bookOverview'],
          aboutAuthor: maps[i]['aboutAuthor'],
          createdAt: maps[i]['createdAt'] != null
              ? DateTime.parse(maps[i]['createdAt'])
              : null,
          updatedAt: maps[i]['updatedAt'] != null
              ? DateTime.parse(maps[i]['updatedAt'])
              : null,
          status: maps[i]['status'],
        );
      });
    } catch (e) {
      print('Error retrieving solo saved books: $e');
      return [];
    }
  }

  /// Remove a solo saved book by its id.
  Future<int> unsaveSoloBook(int bookId) async {
    try {
      final db = await database;
      return await db.delete(
        'saved_books',
        where: 'id = ?',
        whereArgs: [bookId],
      );
    } catch (e) {
      print('Error unsaving solo book: $e');
      return 0;
    }
  }

  /// Check if a solo book with the given id is saved.
  Future<bool> isSoloBookSaved(int bookId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'saved_books',
        where: 'id = ?',
        whereArgs: [bookId],
      );
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking solo book saved status: $e');
      return false;
    }
  }

  // ===========================================================================
  //                           BUNDLE METHODS
  // ===========================================================================

  /// Save a bundle.
  ///
  /// This saves the bundle metadata into `saved_bundles` and each book in
  /// the bundle into the `saved_bundle_books` table.
  Future<int> saveBundle(BundleModel bundle) async {
    EasyLoading.show(
      status: 'Saving Bundle...',
      maskType: EasyLoadingMaskType.black,
      dismissOnTap: false,
    );
    try {
      final db = await database;
      String? localImage;
      if (bundle.image != null &&
          bundle.image!.isNotEmpty &&
          bundle.image!.startsWith('http')) {
        localImage = await downloadAndSaveImage(bundle.image!);
      } else {
        localImage = bundle.image;
      }

      Map<String, dynamic> data = {
        'id': bundle.id,
        'name': bundle.name,
        'image': localImage,
        'description': bundle.description,
        'badge': bundle.badge != null ? jsonEncode(bundle.badge) : null,
        'createdAt': bundle.createdAt?.toIso8601String(),
        'updatedAt': bundle.updatedAt?.toIso8601String(),
      };

      int result = await db.insert(
        'saved_bundles',
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Save each book in the bundle.
      if (bundle.booksList != null && bundle.booksList!.isNotEmpty) {
        for (var book in bundle.booksList!) {
          await saveBundleBook(book, bundle.id!);
        }
      }
      EasyLoading.dismiss();
      return result;
    } catch (e) {
      EasyLoading.dismiss();
      print('Error saving bundle: $e');
      rethrow;
    }
  }

  /// Save a book that belongs to a bundle in the `saved_bundle_books` table.
  Future<int> saveBundleBook(BooksModel book, int bundleId) async {
    try {
      final db = await database;
      String? localCover;
      if (book.image != null &&
          book.image!.isNotEmpty &&
          book.image!.startsWith('http')) {
        localCover = await downloadAndSaveImage(book.image!);
      } else {
        localCover = book.image;
      }

      Map<String, dynamic> data = {
        'bundleId': bundleId,
        'bookId': book.id,
        'title': book.title,
        'content': book.content,
        'cover': localCover,
        'categoryId': book.categoryId,
        'time': book.duration,
        'pages': book.pages,
        'author': book.author,
        // 'isPremium': book.isPremium ? 1 : 0,
        'tags': jsonEncode(book.tags),
        'keyPoints': jsonEncode(book.keyPoints),
        'bookOverview': book.bookOverview,
        'aboutAuthor': book.aboutAuthor,
        'createdAt': book.createdAt?.toIso8601String(),
        'updatedAt': book.updatedAt?.toIso8601String(),
        'status': book.status,
      };

      int result = await db.insert(
        'saved_bundle_books',
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return result;
    } catch (e) {
      print('Error saving bundle book: $e');
      rethrow;
    }
  }

  /// Retrieve all saved bundles along with their associated bundle books.
  Future<List<BundleModel>> getSavedBundles() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> bundlesMaps =
          await db.query('saved_bundles');
      List<BundleModel> bundles = [];

      for (var bundleMap in bundlesMaps) {
        // Retrieve books belonging to this bundle.
        final List<Map<String, dynamic>> bookMaps = await db.query(
          'saved_bundle_books',
          where: 'bundleId = ?',
          whereArgs: [bundleMap['id']],
        );
        List<BooksModel> booksList = [];
        for (var map in bookMaps) {
          List<String>? decodedTags;
          if (map['tags'] != null && map['tags'] != 'null') {
            final tagsDecoded = jsonDecode(map['tags']);
            if (tagsDecoded is List) {
              decodedTags = List<String>.from(tagsDecoded);
            }
          }
          List<String>? decodedKeyPoints;
          if (map['keyPoints'] != null && map['keyPoints'] != 'null') {
            final keyPointsDecoded = jsonDecode(map['keyPoints']);
            if (keyPointsDecoded is List) {
              decodedKeyPoints = List<String>.from(keyPointsDecoded);
            }
          }
          BooksModel book = BooksModel(
            id: map['bookId'],
            title: map['title'],
            content: map['content'],
            image: map['cover'],
            categoryId: map['categoryId'],
            duration: map['time'],
            pages: map['pages'],
            author: map['author'],
            isPremium: map['isPremium'] == 1,
            tags: decodedTags,
            keyPoints: decodedKeyPoints,
            bookOverview: map['bookOverview'],
            aboutAuthor: map['aboutAuthor'],
            createdAt: map['createdAt'] != null
                ? DateTime.parse(map['createdAt'])
                : null,
            updatedAt: map['updatedAt'] != null
                ? DateTime.parse(map['updatedAt'])
                : null,
            status: map['status'],
          );
          booksList.add(book);
        }

        var badge;
        if (bundleMap['badge'] != null) {
          badge = BadgeModel.fromJson(jsonDecode(bundleMap['badge']));
        }

        BundleModel bundle = BundleModel(
          id: bundleMap['id'],
          name: bundleMap['name'],
          image: bundleMap['image'],
          description: bundleMap['description'],
          booksList: booksList,
          badge: badge,
          createdAt: bundleMap['createdAt'] != null
              ? DateTime.parse(bundleMap['createdAt'])
              : null,
          updatedAt: bundleMap['updatedAt'] != null
              ? DateTime.parse(bundleMap['updatedAt'])
              : null,
        );
        bundles.add(bundle);
      }
      return bundles;
    } catch (e) {
      print('Error retrieving saved bundles: $e');
      return [];
    }
  }

  /// Remove a saved bundle and all books associated with it.
  Future<int> unsaveBundle(int bundleId) async {
    try {
      final db = await database;
      // Remove bundle books.
      await db.delete(
        'saved_bundle_books',
        where: 'bundleId = ?',
        whereArgs: [bundleId],
      );
      // Remove the bundle itself.
      return await db.delete(
        'saved_bundles',
        where: 'id = ?',
        whereArgs: [bundleId],
      );
    } catch (e) {
      print('Error unsaving bundle: $e');
      return 0;
    }
  }

  Future<bool> isBundleSaved(int bundleId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'saved_bundles',
        where: 'id = ?',
        whereArgs: [bundleId],
      );
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking if bundle is saved: $e');
      return false;
    }
  }

  /// Update the status of a specific book in a bundle.
  Future<int> updateBundleBookStatus({
    required int bundleId,
    required int bookId,
    required int? nextBookId,
    required String newStatus,
  }) async {
    try {
      final db = await database;
      // Update the current book's status.
      int count = await db.update(
        'saved_bundle_books',
        {'status': newStatus},
        where: 'bundleId = ? AND bookId = ?',
        whereArgs: [bundleId, bookId],
      );

      // If nextBookId is provided, update its status to 'unlocked'.
      if (nextBookId != null) {
        final r = await db.update(
          'saved_bundle_books',
          {'status': 'unlocked'},
          where: 'bundleId = ? AND bookId = ?',
          whereArgs: [bundleId, nextBookId],
        );
        print('This is the result of the update: $r');
      }

      return count;
    } catch (e) {
      print('Error updating bundle book status: $e');
      return 0;
    }
  }

  // ===========================================================================
  //                         SYNC STATUS METHODS
  // ===========================================================================

  /// Sync book statuses between the local database and the API.
  ///
  /// This example assumes an API endpoint that returns a list of objects
  /// in the form: { "id": 1, "status": "completed" }.
  /// The update is performed on both solo books (in `saved_books`)
  /// and bundle books (in `saved_bundle_books`).
  Future<void> syncBookStatuses() async {
    try {
      final db = await database;
      // Call your API endpoint.
      final response =
          await http.get(Uri.parse('https://api.example.com/bookStatuses'));

      if (response.statusCode == 200) {
        final apiStatuses = jsonDecode(response.body);
        for (var statusData in apiStatuses) {
          // Update solo books.
          await db.update(
            'saved_books',
            {'status': statusData['status']},
            where: 'id = ?',
            whereArgs: [statusData['id']],
          );
          // Update bundle books (using the bookId field).
          await db.update(
            'saved_bundle_books',
            {'status': statusData['status']},
            where: 'bookId = ?',
            whereArgs: [statusData['id']],
          );
        }
      } else {
        print('Failed to fetch book statuses from API.');
      }
    } catch (e) {
      print('Error syncing book statuses: $e');
    }
  }
}
