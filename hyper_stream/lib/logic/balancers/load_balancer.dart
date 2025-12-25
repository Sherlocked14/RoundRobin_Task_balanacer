abstract class LoadBalancer {
  int chooseWorker(int totalWorkers);
}

class RoundRobinBalancer implements LoadBalancer {
  int _currentIndex;

  RoundRobinBalancer() : _currentIndex = 0;

  @override
  int chooseWorker(int totalWorkers) {
    if (totalWorkers <= 0) {
      throw Exception("Total workers must be greater than zero.");
    } else {
      int choseIndex = _currentIndex;
      _currentIndex = (_currentIndex + 1) % totalWorkers;
      return choseIndex;
    }
  }
}
