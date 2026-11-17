// Вердикт операции с данными (лекция C8): ожидаемый отказ — это ЗНАЧЕНИЕ,
// а не исключение, летящее через UI.

sealed class Result<T> {
  const Result();
}

/// Успех: внутри — данные.
class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

/// Отказ: внутри — сообщение для пользователя (по-русски).
class Err<T> extends Result<T> {
  const Err(this.msg);
  final String msg;
}
// switch по sealed-типу исчерпывающий: компилятор не даст забыть ветку Err.
