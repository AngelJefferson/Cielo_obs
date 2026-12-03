// Angel Jefferson Sanchez Ventura
// Matricula:2021-1816
import '../../core/constants/db_constants.dart';

class Perfil {
  const Perfil({
    this.id = 1,
    required this.nombre,
    required this.apellido,
    required this.matricula,
    required this.fotoPath,
    required this.frase,
  });

  final int id;
  final String nombre;
  final String apellido;
  final String matricula;
  final String fotoPath; 
  final String frase;

  String get nombreCompleto => '$nombre $apellido';

  Perfil copyWith({
    String? nombre,
    String? apellido,
    String? matricula,
    String? fotoPath,
    String? frase,
  }) =>
      Perfil(
        id: id,
        nombre: nombre ?? this.nombre,
        apellido: apellido ?? this.apellido,
        matricula: matricula ?? this.matricula,
        fotoPath: fotoPath ?? this.fotoPath,
        frase: frase ?? this.frase,
      );

  Map<String, Object?> toMap() => {
        DbConstants.cId: id,
        DbConstants.cNombre: nombre,
        DbConstants.cApellido: apellido,
        DbConstants.cMatricula: matricula,
        DbConstants.cFotoPath: fotoPath,
        DbConstants.cFrase: frase,
      };

  factory Perfil.fromMap(Map<String, Object?> m) => Perfil(
        id: m[DbConstants.cId] as int? ?? 1,
        nombre: m[DbConstants.cNombre] as String? ?? '',
        apellido: m[DbConstants.cApellido] as String? ?? '',
        matricula: m[DbConstants.cMatricula] as String? ?? '',
        fotoPath: m[DbConstants.cFotoPath] as String? ?? '',
        frase: m[DbConstants.cFrase] as String? ?? '',
      );
}
