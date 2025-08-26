
class ModelItemOperation {
  String urlImage;
  NameScreenOperation nameScreenOperation;

  ModelItemOperation({
    required this.urlImage,
    required this.nameScreenOperation,
  });
}

enum NameScreenOperation{
  reviewProductScreen,
  addCategoryScreen,
  allCategoryScreen,
  allUsersScreen,
  faqScreen,
}