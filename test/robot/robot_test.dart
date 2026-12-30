import 'robot.dart';

void main() => robot(
  const int.fromEnvironment('FROM'),
  const int.fromEnvironment('TO', defaultValue: 10),
);
