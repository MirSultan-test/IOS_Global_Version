class VideoModel {
  VideoModel({
    this.id,
    this.title,
    this.imgPath,
    this.showingVideo,
  });

  VideoModel.fromJson(dynamic json) {
    id = json['id'];
    title = json['title'];
    imgPath = json['imgPath'];
    showingVideo = json['imgPath'] + json['showingVideo'];
  }
  num? id;
  String? title;
  String? showingVideo;
  String? imgPath;
  VideoModel copyWith({
    num? id,
    String? title,
    String? showingVideo,
    String? imgPath,
  }) =>
      VideoModel(
        id: id ?? this.id,
        title: title ?? this.title,
        showingVideo: showingVideo ?? this.showingVideo,
        imgPath: imgPath ?? this.imgPath,
      );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['title'] = title;
    map['showingVideo'] = showingVideo;
    map['imgPath'] = imgPath;
    return map;
  }
}
