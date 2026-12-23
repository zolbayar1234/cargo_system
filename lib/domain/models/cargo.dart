enum CargoStatus{
  registered('Бүртгүүлсэн'),
  atWarehouse('Агуулахад ирсэн'),
  Transit('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');
}
class CargoHsitory{
  final CargoStatus status;
  final DateTime changedAt;
  CargoHsitory({
    
  })
}