import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:hyper_stream/core/models/task.dart';

class Worker {
  final String id;
  bool isBusy;
  Isolate? _isolate;
  SendPort? _isolateSendPort; //isiolate's send port to send messages to it
  Function? onTaskCompleted;
  final ReceivePort _mainReceivePort =
      ReceivePort(); //main thread's port to receive messages from the isolate

  final Completer<void> _readyCompleter = Completer<void>();

  Worker({required this.id, this.isBusy = false});

  Future<void> init() async {
    print("Worker $id: Spawning isolate...");
    _isolate = await Isolate.spawn(
      _workerEntryPoint,
      _mainReceivePort.sendPort,
    );
    print("Worker $id: Isolate spawned.");

    _mainReceivePort.listen((message) {
      if (message is SendPort) {
        _isolateSendPort = message;
        print("Worker $id: Isolate is ready.");
        _readyCompleter.complete();
      } else {
        // Handle other messages from the isolate
        print("Worker $id: Received message from isolate: $message");
        isBusy = false;

        if (onTaskCompleted != null) {
          onTaskCompleted!();
        }
      }
    });

    await _readyCompleter.future;
  }

  static void _workerEntryPoint(SendPort mainSendPort) {
    // this is static beacuse isolate cannot access instance members int he heap of main thread
    /*we are creating a function that can be called insode the isolate 
    and it takes the sendPort which contains the address of the main thread's receive port*/
    print("Worker isolate: Initializing...");
    final ReceivePort isolateReceivePort =
        ReceivePort(); //isolate's receive port to get messages from main thread
    // Send the isolate's send port to the main thread
    mainSendPort.send(isolateReceivePort.sendPort);
    print("Worker isolate: Ready to receive messages.");
    isolateReceivePort.listen((message) {
      print("Worker isolate: Received message: $message");
      // Simulate some work
      // After processing, send a message back to the main thread
      sleep(Duration(seconds: 2));

      mainSendPort.send("Task completed: $message");
    });
  }

  void sendTask(String task) {
    if (_isolateSendPort == null) {
      print("Error: Worker not ready!");
      return;
    }
    isBusy = true;
    _isolateSendPort!.send(task);
  }

  void kill() {
    _isolate?.kill();
    _mainReceivePort.close();
  }
}
