class AppItem {
  final String id;
  final String name;
  final String description;
  final String logoAsset;
  final String url;
  final bool isNew;

  const AppItem({
    required this.id,
    required this.name,
    required this.description,
    required this.logoAsset,
    required this.url,
    this.isNew = false,
  });

}
