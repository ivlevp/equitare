import 'package:get/get_navigation/src/root/internacionalization.dart';

class EqTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'ru': {
          'title': 'Подвезу!',
          'Error': 'Ошибка',
          'Failed to process request.': 'Невозможно обработать запрос.',
          'Where to?': 'Куда?',
          'Hint': 'Подсказка',
          'Tap on map to change circle position.':
              'Нажмите на карту, чтобы изменить позицию круга. Это область доставки.',
          'Enter where to.':
              'Введите место назначения и выберите его из списка.',
          'Your search did not match any place.':
              'По данному запросу ничего не найдено.',
        },
      };
}
