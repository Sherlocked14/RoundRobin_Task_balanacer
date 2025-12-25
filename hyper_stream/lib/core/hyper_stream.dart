import 'dart:async';

import 'package:hyper_stream/core/models/task.dart';
import 'package:hyper_stream/logic/balancers/load_balancer.dart';
import 'package:hyper_stream/logic/worker/worker.dart';

class HyperStream {
  final int workerCount;
  final LoadBalancer _loadBalancer;
  final List<Worker> _workers = [];
  final List<Task> _taskQueue = [];

  HyperStream({required this.workerCount, required LoadBalancer loadBalancer})
    : _loadBalancer = loadBalancer;

  Future<void> init() async {
    print(" HyperStream: Initializing with $workerCount workers...");

    for (var i = 0; i < workerCount; i++) {
      final worker = Worker(id: 'worker_$i');
      worker.onTaskCompleted = () {
        _dispatchTasks();
      };
      _workers.add(worker);
    }

    await Future.wait(_workers.map((w) => w.init()));
  }

  void addTask(Task task) {
    _taskQueue.add(task);
    _taskQueue.sort();
    _dispatchTasks();
  }

  void _dispatchTasks() {
    if (_taskQueue.isEmpty) return;
    final availableWorkers = _workers.where((w) => !w.isBusy).toList();

    if (availableWorkers.isEmpty) {
      print(" HyperStream: No available workers to dispatch tasks.");
      return;
    }

    final winnerIndex = _loadBalancer.chooseWorker(availableWorkers.length);
    final winnerWokrer = availableWorkers[winnerIndex];

    final task = _taskQueue.removeAt(0);
    print(
      " HyperStream: Dispatching task ${task.id} to worker ${winnerWokrer.id}",
    );
    winnerWokrer.sendTask(" Task data for ${task.id} ");

    if (_taskQueue.isNotEmpty && availableWorkers.length > 1) {
      _dispatchTasks();
    }
  }

  void shutdown() {
    for (var w in _workers) {
      w.kill();
    }
  }
}
