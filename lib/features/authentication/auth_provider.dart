import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../data/repositories/erp_repository.dart';

class AuthState {
  const AuthState({
    this.user,
    this.branches = const [],
    this.activeBranchId,
    this.financialYear = '2026-2027',
    this.isLoading = true,
    this.error,
  });

  final Map<String, dynamic>? user;
  final List<Map<String, dynamic>> branches;
  final int? activeBranchId;
  final String financialYear;
  final bool isLoading;
  final String? error;

  bool get isAuthenticated => user != null;
  String get roleName => user?['roleName']?.toString() ?? 'Guest';
  String get userName => user?['name']?.toString() ?? 'Hopkid User';

  bool hasPermission(String module, [String action = 'canView']) {
    if (user == null) return false;
    if (roleName == 'Super Admin') return true;
    final perms = user?['permissions'];
    if (perms is Map && perms[module] is Map) {
      return perms[module][action] == true;
    }
    return false;
  }

  AuthState copyWith({
    Map<String, dynamic>? user,
    bool clearUser = false,
    List<Map<String, dynamic>>? branches,
    int? activeBranchId,
    bool clearBranch = false,
    String? financialYear,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      branches: branches ?? this.branches,
      activeBranchId: clearBranch ? null : (activeBranchId ?? this.activeBranchId),
      financialYear: financialYear ?? this.financialYear,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  late final ErpRepository _repo;

  @override
  AuthState build() {
    _repo = ErpRepository(onUnauthorized: () {
      state = state.copyWith(clearUser: true, isLoading: false);
    });
    _restoreSession();
    return const AuthState(isLoading: true);
  }

  ErpRepository get repo => _repo;

  Future<void> _restoreSession() async {
    final token = await SecureStorageService.readToken();
    if (token == null || token.isEmpty) {
      state = state.copyWith(isLoading: false);
      return;
    }
    try {
      final res = await _repo.fetchMe();
      final branches = List<Map<String, dynamic>>.from(res['branches'] ?? []);
      final user = Map<String, dynamic>.from(res['user'] as Map);
      state = state.copyWith(
        user: user,
        branches: branches,
        activeBranchId: user['branchId'] as int? ?? (branches.isNotEmpty ? branches.first['id'] as int? : null),
        isLoading: false,
      );
    } catch (_) {
      await SecureStorageService.clearToken();
      state = state.copyWith(clearUser: true, isLoading: false);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _repo.login(username, password);
      final branches = List<Map<String, dynamic>>.from(res['branches'] ?? []);
      final user = Map<String, dynamic>.from(res['user'] as Map);
      state = state.copyWith(
        user: user,
        branches: branches,
        activeBranchId: user['branchId'] as int? ?? (branches.isNotEmpty ? branches.first['id'] as int? : null),
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  Future<bool> storeLogin(int branchId, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _repo.storeLogin(branchId, password);
      final branches = List<Map<String, dynamic>>.from(res['branches'] ?? []);
      final user = Map<String, dynamic>.from(res['user'] as Map);
      state = state.copyWith(
        user: user,
        branches: branches,
        activeBranchId: branchId,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  void setFinancialYear(String fy) {
    state = state.copyWith(financialYear: fy);
  }

  void setActiveBranch(int? branchId) {
    state = state.copyWith(activeBranchId: branchId, clearBranch: branchId == null);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = state.copyWith(clearUser: true, isLoading: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
