/// Datos del observador que usa la app (un único registro, id = 1).
class Perfil {
  final String nombre;
  final String apellido;
  final String matricula;
  final String? fotoPath;
  final String frase;

  const Perfil({
    required this.nombre,
    required this.apellido,
    required this.matricula,
    this.fotoPath,
    required this.frase,
  });

  String get nombreCompleto => '$nombre $apellido'.trim();

  Map<String, Object?> toMap() => {
        'id': 1,
        'nombre': nombre,
        'apellido': apellido,
        'matricula': matricula,
        'foto_path': fotoPath,
        'frase': frase,
      };

  factory Perfil.fromMap(Map<String, Object?> m) => Perfil(
        nombre: (m['nombre'] as String?) ?? '',
        apellido: (m['apellido'] as String?) ?? '',
        matricula: (m['matricula'] as String?) ?? '',
        fotoPath: m['foto_path'] as String?,
        frase: (m['frase'] as String?) ?? '',
      );
}
