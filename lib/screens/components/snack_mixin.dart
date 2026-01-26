import 'package:flutter/material.dart';

mixin SnackMixin<T extends StatefulWidget> on State<T> {
  SnackBar snack(String msg) => SnackBar(content: Text(msg));
  SnackBar snackError(String msg) => SnackBar(content: Text('Erro: $msg'));
}
