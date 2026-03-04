import 'package:flutter/material.dart';

abstract class BaseController<T> {
   
bool isLoading = false;
bool isSaving = false;
bool hasError = false;
String lastError = '';

List<T> lastFetched = [];
DateTime? lastFetchTime;

SnackBar snack(String msg) => SnackBar(content: Text(msg));
SnackBar snackError(String msg) => SnackBar(content: Text('Erro: $msg'));


}