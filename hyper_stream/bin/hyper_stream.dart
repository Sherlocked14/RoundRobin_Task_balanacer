import 'package:hyper_stream/core/hyper_stream.dart';
import 'package:hyper_stream/core/models/task.dart';
import 'package:hyper_stream/logic/balancers/load_balancer.dart';

void main() async {
  final engine = HyperStream(
    workerCount: 3,
    loadBalancer: RoundRobinBalancer(),
  );

  await engine.init();
  print("---------------- HyperStream Engine Initialized ----------------");

  engine.addTask(
    Task(id: "Task_A", durationMs: 1000, priority: TaskPriority.low),
  );
  engine.addTask(
    Task(id: "Task_B", durationMs: 1000, priority: TaskPriority.low),
  );
  engine.addTask(
    Task(id: "Task_C", durationMs: 1000, priority: TaskPriority.low),
  );

  engine.addTask(
    Task(id: "Task_D_VIP", durationMs: 1000, priority: TaskPriority.critical),
  );

  engine.addTask(
    Task(id: "Task_E", durationMs: 1000, priority: TaskPriority.low),
  );

  print("---------------- All Tasks Added ----------------");
  await Future.delayed(Duration(seconds: 10));
  engine.shutdown();
}
