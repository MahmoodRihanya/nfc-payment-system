import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'branches_state.dart';

class BranchesCubit extends Cubit<BranchesState> {
  BranchesCubit() : super(BranchesLoading()) {
    loadBranches();
  }

  Future<void> loadBranches() async {
    emit(BranchesLoading());
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.branches);
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      final branches = rawList
          .map((e) => BranchModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(BranchesLoaded(branches));
    } on ApiException catch (e) {
      emit(BranchesError(e.message));
    }
  }

  Future<bool> createBranch({required String name, String? address}) async {
    try {
      await ApiClient.instance.post(
        ApiEndpoints.branches,
        data: {'name': name, if (address != null && address.isNotEmpty) 'address': address},
      );
      await loadBranches();
      return true;
    } on ApiException catch (e) {
      emit(BranchesError(e.message));
      return false;
    }
  }
}
