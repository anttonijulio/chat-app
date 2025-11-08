import 'package:flutter/material.dart';

extension BuildContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  MediaQueryData get media => MediaQuery.of(this);
  double get top => media.padding.top;
  double get bottom => media.padding.bottom;
  void unfocus({UnfocusDisposition disposition = UnfocusDisposition.scope}) {
    FocusScope.of(this).unfocus(disposition: disposition);
  }

  void requestFocus([FocusNode? node]) {
    FocusScope.of(this).requestFocus(node);
  }
}
