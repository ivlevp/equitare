import 'package:get/get_navigation/src/root/internacionalization.dart';

class EqTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'ru': {
          'title': 'Подвезу!',
          'Error': 'Ошибка',
          'Info': 'Информация',
          'Settings': 'Настройки',
          'Chats': 'Чаты',
          'Your ride request has been submitted.':
              'Ваш запрос на поездку принят.',
          'Failed to process request.': 'Невозможно обработать запрос.',
          'Where to?': 'Куда?',
          'Hint': 'Подсказка',
          'Too close to origin.': 'Слишком близко.',
          'Tap on map to change circle position.':
              'Нажмите на карту, чтобы изменить позицию круга. Это область доставки.',
          'Enter where to.':
              'Введите место назначения и выберите его из списка.',
          'Your search did not match any place.':
              'По данному запросу ничего не найдено.',
        },
      };
}
