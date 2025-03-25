import 'package:com.grozziie.printer/document_section/thermal/provider/thermal_pdf_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../document_section/dot/provider/dot_image_provider.dart';
import '../document_section/dot/provider/dot_pdf_provider.dart';
import '../document_section/thermal/provider/thermal_image_provider.dart';

extension Providers on BuildContext {
  /// Document Section
  DotPdfProvider get dotPdfProvider => Provider.of<DotPdfProvider>(this, listen: false);
  DotImageProvider get dotImageProvider => Provider.of<DotImageProvider>(this, listen: false);
  ThermalPdfProvider get thermalPdfProvider => Provider.of<ThermalPdfProvider>(this, listen: false);
  ThermalImageProvider get thermalImageProvider => Provider.of<ThermalImageProvider>(this, listen: false);
}
