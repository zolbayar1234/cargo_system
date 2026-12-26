String? validateName(String? value){
  final val = value?.trim() ?? '';
  if (val.isEmpty) return 'Нэрээ оруулаарай!';
  if (val.length < 3) return 'Хамгийн багадаа 3 тэмдэгт';
  return null;
}
String? validatePhone(String? value){
  final val = value?.trim() ?? '';
  if (val.isEmpty) return 'Дугаараа оруулна уу!';
  if (!RegExp(r'^[6-9]\d{7}$').hasMatch(val)) {
    return 'Утас 8 оронтой, 6–9-өөр эхэлнэ';
  }
  return null;
}
String? validatePassword(String? value){
  final val = value?.trim() ?? '';
  if(val.isEmpty) return 'Нууц үгээ оруулна уу!';
  if(val.length < 6) return 'Хамгийн багадаа 6 тэмдэгт оруулна уу';
  return null;
}
String? validateTrackCode(String? value){
  final val = value?.trim() ?? '';
  if(val.isEmpty) return 'Тракийн кодыг оруулна уу!';
  if (!RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(val)) {
    return '8–20 тэмдэгт';
  }
  return null;
}
String? validateDescription(String? value){
  final val = value?.trim() ?? '';
  if(val.isEmpty) return 'Барааны description оруулна уу!';
  return null;
}