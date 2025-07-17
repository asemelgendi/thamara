import 'package:get/get.dart';
import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/bundle_model.dart';
import 'package:thamra/services/book_storage_service.dart';

class SavedController extends GetxController {
  final BookStorageService _bookStorageService = BookStorageService();
  final RxBool isLoading = false.obs;
  final RxBool isLoadingBundles = false.obs;

  //Saved Books Variables:
  final RxBool isLoadingBooks = false.obs;
  final RxList<BooksModel> savedBooks = <BooksModel>[].obs;

  //Selected Bundles Variables:
  Rxn<BundleModel> selectedOfflineBundle = Rxn<BundleModel>();
  final RxDouble progress = 0.0.obs;
  var selectedBundleBooks = <BooksModel>[].obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    fetchSavedBooks();
    fetchSavedBundles();
  }

  Future<void> fetchSavedBooks() async {
    isLoadingBooks.value = true;
    savedBooks.clear();
    final books = await _bookStorageService.getSoloSavedBooks();
    print('This is the length of the books: ${books.length}');
    savedBooks.addAll(books);
    isLoadingBooks.value = false;
  }

  double calculateBundleProgress(BundleModel bundle) {
    if (bundle.booksList == null || bundle.booksList!.isEmpty) return 0.0;
    final completedCount =
        bundle.booksList!.where((book) => book.status == 'completed').length;
    return (completedCount / bundle.booksList!.length) * 100;
  }

  final RxList<String> savedItems = <String>[].obs;
  final RxList<BundleModel> myBundles = <BundleModel>[].obs;
  void fetchSavedBundles() async {
    isLoadingBundles.value = true;
    try {
      final bundles = await BookStorageService().getSavedBundles();

      myBundles.assignAll(bundles);
    } catch (error) {
      print('Error fetching saved bundles: $error');
    } finally {
      isLoadingBundles.value = false;
    }
  }
}
