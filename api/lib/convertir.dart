/// Convierte a entero un número que MySQL devuelve como texto.
int aEntero(Object? valor) => int.parse('$valor');

/// Convierte a decimal un número que MySQL devuelve como texto (DECIMAL).
double aDecimal(Object? valor) => double.parse('$valor');
