import 'package:equatable/equatable.dart';

class BranchModel extends Equatable {
  final String id;
  final String name;
  final String? address;

  const BranchModel({required this.id, required this.name, this.address});

  factory BranchModel.fromJson(Map<String, dynamic> json) => BranchModel(
    id: json['id'] as String,
    name: json['name'] as String? ?? '—',
    address: json['address'] as String?,
  );

  @override
  List<Object?> get props => [id, name, address];
}

abstract class BranchesState extends Equatable {
  const BranchesState();
  @override
  List<Object?> get props => [];
}

class BranchesLoading extends BranchesState {}

class BranchesLoaded extends BranchesState {
  final List<BranchModel> branches;
  const BranchesLoaded(this.branches);
  @override
  List<Object?> get props => [branches];
}

class BranchesError extends BranchesState {
  final String message;
  const BranchesError(this.message);
  @override
  List<Object?> get props => [message];
}
