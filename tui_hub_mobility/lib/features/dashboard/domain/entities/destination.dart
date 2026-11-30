import 'package:equatable/equatable.dart';

class Destination extends Equatable {
  const Destination(this.name, {this.image});

  final String name;
  final Uri? image;

  @override
  List<Object?> get props => [name, image];
}
