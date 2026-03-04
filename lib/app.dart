import 'package:candidate_crud_refactor/core/router/app_router.dart';
import 'package:flutter/material.dart';

class CandidateCrudApp extends StatelessWidget {
  const CandidateCrudApp({super.key});
  

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Candidate CRUD (Refactor)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      routerConfig: AppRouter.router,
    );
  }
}
