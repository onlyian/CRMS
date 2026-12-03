import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/staff_user.dart';
import '../views/login_screen.dart';
import '../views/signup_screen.dart';
import '../views/pending_screen.dart';
import '../views/file_detail_screen.dart';
import '../views/custody_action_screen.dart';
import '../views/label_screen.dart';
import '../views/widgets/workspace_shell.dart';
import 'auth_provider.dart';
import '../views/dashboard_screen.dart';
import '../views/file_register_screen.dart';
import '../views/requests_screen.dart';
import '../views/handovers_screen.dart';
import '../views/lookup_screen.dart';
import '../views/reports_screen.dart';
import '../views/staff_screen.dart';
import '../views/register_file_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.read(authProvider);
  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: session,
    redirect: (_,state) {
      final path=state.uri.path;
      final guest=path=='/login'||path=='/signup';
      final user=session.user;
      if(user==null)return guest?null:'/login';
      if(!user.approved)return path=='/pending'?null:'/pending';
      if(guest||path=='/pending'||path=='/')return '/home';
      if(user.role!=StaffRole.manager && (['/reports','/staff','/files/new'].contains(path)||path.endsWith('/label'))) return '/home';
      return null;
    },
    routes:[
      GoRoute(path:'/',redirect:(_,__)=>'/home'),
      GoRoute(path:'/login',builder:(_,__)=>const LoginScreen()),
      GoRoute(path:'/signup',builder:(_,__)=>const SignupScreen()),
      GoRoute(path:'/pending',builder:(_,__)=>const PendingScreen()),
      ShellRoute(builder:(_,state,child)=>WorkspaceShell(child,state.uri.path),routes:[
        GoRoute(path:'/home',builder:(_,__)=>const DashboardScreen()),
        GoRoute(path:'/files',builder:(_,s)=>FileRegisterScreen(key:ValueKey(s.uri.toString()),initialQuery:s.uri.queryParameters['q']??'', initialFilter:s.uri.queryParameters['filter']??'All')),
        GoRoute(path:'/requests',builder:(_,__)=>const RequestsScreen()),
        GoRoute(path:'/handovers',builder:(_,__)=>const HandoversScreen()),
        GoRoute(path:'/lookup',builder:(_,__)=>const LookupScreen()),
        GoRoute(path:'/reports',builder:(_,__)=>const ReportsScreen()),
        GoRoute(path:'/staff',builder:(_,__)=>const StaffScreen()),
        GoRoute(path:'/files/new',builder:(_,__)=>const RegisterFileScreen()),

        GoRoute(path:'/files/:id',builder:(_,s)=>FileDetailScreen(int.tryParse(s.pathParameters['id']!)??-1)),
        GoRoute(path:'/files/:id/label',builder:(_,s)=>LabelScreen(int.tryParse(s.pathParameters['id']!)??-1)),
        GoRoute(path:'/files/:id/action/:action',builder:(_,s)=>CustodyActionScreen(int.tryParse(s.pathParameters['id']!)??-1,
          s.pathParameters['action']!,int.tryParse(s.uri.queryParameters['handover']??''))),
      ]),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
