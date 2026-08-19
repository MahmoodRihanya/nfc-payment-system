import 'package:equatable/equatable.dart';

abstract class CreateCardState extends Equatable {
  const CreateCardState();
  @override
  List<Object?> get props => [];
}

class CreateCardInitial extends CreateCardState {}

class CreateCardSubmitting extends CreateCardState {}

/// نجاح الإنشاء — activationCode ألغي تماماً (لا وجود لتسجيل دخول الزبون
/// بعد اليوم). نعرض بدلاً منه cardNumber كمرجع بصري بسيط للزبون.
class CreateCardSuccess extends CreateCardState {
  final String customerName;
  final String customerPhone;
  final String cardNumber;

  const CreateCardSuccess({
    required this.customerName,
    required this.customerPhone,
    required this.cardNumber,
  });

  @override
  List<Object?> get props => [customerName, customerPhone, cardNumber];
}

class CreateCardError extends CreateCardState {
  final String message;
  const CreateCardError(this.message);
  @override
  List<Object?> get props => [message];
}
