class MediaType {
  final String type;
  final String subtype;
  const MediaType(this.type, this.subtype);

  @override
  String toString() => '$type/$subtype';
}
