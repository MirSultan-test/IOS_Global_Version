import 'dart:typed_data';

class MainContainerModelClass2 {
  final int? id;
  final String containerName;
  final int containerHeight;
  final int containerWidth;
  final Uint8List? containerImageBitmapData;



  MainContainerModelClass2({
    this.id,
    required this.containerName,
    required this.containerHeight,
    required this.containerWidth,
    this.containerImageBitmapData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'containerName': containerName,
      'containerHeight': containerHeight,
      'containerWidth': containerWidth,
      'containerImageBitmapData': containerImageBitmapData,
    };
  }

  static MainContainerModelClass2 fromMap(Map<String, dynamic> map) {
    return MainContainerModelClass2(
      id: map['id'],
      containerName: map['containerName'],
      containerHeight: map['containerHeight'],
      containerWidth: map['containerWidth'],
      containerImageBitmapData: map['containerImageBitmapData'],
    );
  }

}



