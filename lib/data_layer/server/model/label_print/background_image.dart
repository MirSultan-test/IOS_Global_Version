import '../../../../utility/env.dart';

class BackgroundImageModelClass {
  int? id;
  String? allBackgroundCategoris;
  String? image;
  int? height;
  int? width;

  BackgroundImageModelClass({
    this.id,
    this.allBackgroundCategoris,
    this.image,
    this.height,
    this.width,
  });

  BackgroundImageModelClass.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    allBackgroundCategoris = json['allBackgroundCategoris'];
    image =
    json['image'] != null ? '${Env.zBaseUrl}/backgroundImgs/${json['image']}' : 'assets/images/default_icon.png';
    height = json['height'];
    width = json['width'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['allBackgroundCategoris'] = allBackgroundCategoris;
    data['image'] = image;
    data['height'] = height;
    data['width'] = width;
    return data;
  }
}

class AdminBackgroundImageModelClass {
  int? id;
  String? allBackgroundCategoris;
  String? image;
  int? height;
  int? width;

  AdminBackgroundImageModelClass({
    this.id,
    this.allBackgroundCategoris,
    this.image,
    this.height,
    this.width,
  });

  AdminBackgroundImageModelClass.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    allBackgroundCategoris = json['allBackgroundCategoris'];
    image = json['image'] != null
        ? '${Env.zBaseUrl}/adminBackgroundImgs/${json['image']}'
        : 'assets/images/default_icon.png';
    height = json['height'];
    width = json['width'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['allBackgroundCategoris'] = allBackgroundCategoris;
    data['image'] = image;
    data['height'] = height;
    data['width'] = width;
    return data;
  }
}
