enum CargoStatus{
  registered,atWarehouse,Transit,arrived,delivered;
  String get label => switch(this){
    CargoStatus.registered => 'Бүртгүүлсэн',
    CargoStatus.atWarehouse => 'Агуулахад ирсэн',
    CargoStatus.Transit => 'Тээвэрлэж байна',
    CargoStatus.arrived => 'УБ-д ирсэн',
    CargoStatus.delivered => 'Олгосон',
  };
  CargoStatus? get next => switch (this){
    CargoStatus.registered => CargoStatus.atWarehouse,
    CargoStatus.atWarehouse => CargoStatus.Transit,
    CargoStatus.Transit => CargoStatus.arrived,
    CargoStatus.arrived => CargoStatus.delivered,
    CargoStatus.delivered => null,
  };
}
class CargoRules{
    static const int tariff = 3200;
    static const int minPrice = 3000;
    static const double minWeight = 0;
    static const double maxWeight = 1000;
    static bool isValidWeight(double weight) => weight > minWeight && weight <= maxWeight;
    static int calculatePrice (double weight){
      if (!isValidWeight(weight)){
        throw ArgumentError('Жин 0-> 1000kg хүртэл байх ёстой');
      }
      final raw = (weight * tariff).round();
      return raw < minPrice ? minPrice : raw;
    }
    static bool canAdvance(
    CargoStatus current,
    CargoStatus next, {
    double? weight,
    }){
      if (current.next != next) return false;
    if (current == CargoStatus.atWarehouse &&
        next == CargoStatus.Transit &&
        (weight == null || !isValidWeight(weight))) {
      return false;
    }
    return true;
    }
  }