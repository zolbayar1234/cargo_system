import '../rules/cargo_rules.dart';

class Cargo{
  final String id;
  final String userId;
  final String trackCode;
  final String description;
  final double? weight;
  final int? price;
  final CargoStatus status;
  final DateTime createdAt;
  
  const Cargo({
    required this.id,
    required this.userId,
    required this.trackCode,
    required this.description,
    this.weight,
    this.price,
    this.status = CargoStatus.registered,
    required this.createdAt,
  });
  bool get canEdit => status == CargoStatus.registered;
  Map<String, Object?> toMap(){
    return{
      'id': id,
      'user_id':userId,
      'track_code':trackCode,
      'description': description,
      'weight':weight,
      'price': price,
      'status':status.name,
      'created_at':createdAt.toIso8601String(),
    };
  }
  factory Cargo.fromMap(Map<String,Object?>map){
    return Cargo(
      id : map['id'] as String,
      userId: map['user_id'] as String,
      trackCode: map['track_code'] as String,
      description: map['description'] as String,
      weight: (map['weight'] as num?)?.toDouble(),
      price: map['price'] as int?,
      status: CargoStatus.values.byName(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
  Cargo copyWith({
    String? trackCode,
    String? description,
    double? weight,
    int? price,
    CargoStatus? status,
  }){
    return Cargo(
      id: id,
      userId: userId,
      trackCode: trackCode ?? this.trackCode,
      description: description ?? this.description,
      weight : weight ?? this.weight,
      price: price ?? this.price,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
  class CargoHistory{
    final String cargoId;
    final CargoStatus status;
    final DateTime changedAt;
    const CargoHistory({
      required this.cargoId,
      required this.status,
      required this.changedAt,
    });
    Map<String,Object?>toMap(){
      return{
        'cargo_id': cargoId,
        'status': status.name,
        'changed_at': changedAt.toIso8601String(),
      };
    }
    factory CargoHistory.fromMap(Map<String,Object?> map){
      return CargoHistory(
        cargoId : map['cargo_id'] as String,
        status : CargoStatus.values.byName(map['status'] as String),
        changedAt : DateTime.parse(map['changed_at'] as String),
      );
    }
  }
