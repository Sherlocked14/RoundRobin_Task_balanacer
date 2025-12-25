# ⚡ HyperStream: High-Performance Task Engine

A multi-threaded, load-balanced task scheduling engine built entirely in **Dart**. 

> **Note:** This project was developed as an advanced engineering exercise to master Dart Concurrency (Isolates), Memory Management, and System Design patterns. It serves as a proof-of-concept for a high-throughput backend job queue.

---

## 🚀 Overview

HyperStream is a simulation of a backend engine (similar to a simplified AWS Lambda or Redis Queue) that processes high-priority tasks without blocking the main event loop. 

Unlike standard `compute()` calls which spawn and kill threads repeatedly, HyperStream utilizes a **Persistent Worker Pool** of long-lived Isolates, significantly reducing memory overhead and startup latency.

## 🛠 Key Features

*   **True Concurrency:** Uses Dart **Isolates** to perform heavy CPU operations off the main thread.
*   **Persistent Thread Pool:** Workers remain alive and listen for new tasks via a bidirectional `SendPort`/`ReceivePort` handshake.
*   **Priority Queueing:** Implements a custom `Comparable` interface to ensure **Critical** tasks are processed before **Low** priority ones, regardless of arrival time.
*   **Load Balancing:** Uses the **Strategy Pattern** to distribute tasks. Currently implements a **Round-Robin** algorithm to ensure fair distribution among workers.
*   **Recursive Dispatch Engine:** A smart event-driven dispatcher that automatically assigns tasks as soon as resources become free.

## 🏗 Architecture & Design Patterns

### 1. The Engine (`HyperStream`)
The central brain. It manages the lifecycle of the Worker Pool and the Priority Queue. It uses **Recursion** to continuously dispatch tasks as long as resources are available.

### 2. The Workers (Long-Lived Isolates)
Each worker runs in its own memory heap.
*   **Communication:** Uses a custom handshake protocol to exchange `SendPorts` upon initialization.
*   **State:** Tracks its own `isBusy` state and notifies the Engine via callbacks when work is complete.

### 3. The Data Structures
*   **Priority Queue:** A dynamic list that auto-sorts tasks based on `TaskPriority` (Critical > High > Medium > Low) and `DateTime` (FIFO for same-priority tasks).

## 💻 Tech Stack

*   **Language:** Dart 3.0+
*   **Core Libraries:** `dart:isolate`, `dart:async`, `dart:collection`
*   **External Dependencies:** None (Pure Dart).

## 🏃‍♂️ How to Run

1.  Clone the repository:
    ```bash
    git clone https://github.com/yourusername/hyper_stream.git
    cd hyper_stream
    ```

2.  Run the simulation:
    ```bash
    dart run bin/main.dart
    ```

## 📊 Sample Output

Notice how `Task_D_VIP` (Critical) jumps ahead of `Task_E` (Low) even though it was added later.

```text
HyperStream: Initializing with 3 workers...
Worker worker_0: Handshake Done. Ready.
Worker worker_1: Handshake Done. Ready.
Worker worker_2: Handshake Done. Ready.
HyperStream: All systems online.
------------------------------------------------
>>> HyperStream: Dispatching Task_A to worker_0
>>> HyperStream: Dispatching Task_B to worker_1
>>> HyperStream: Dispatching Task_C to worker_2
...
Worker worker_0: Finished Processing Task_A
>>> HyperStream: Dispatching Task_D_VIP to worker_0  <-- VIP CUTS THE LINE!
Worker worker_2: Finished Processing Task_B
>>> HyperStream: Dispatching Task_E to worker_2
