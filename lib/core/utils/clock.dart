/// مصدر الوقت (قابل للحقن في الاختبارات لمحاكاة انتهاء المهلة والضمان).
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now();
