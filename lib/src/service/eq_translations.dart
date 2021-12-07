import 'package:get/get_navigation/src/root/internacionalization.dart';

class EqTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'ru': {
          'title': 'Подвезу!',
          'Error': 'Ошибка',
          'Failed to process request.': 'Невозможно обработать запрос.',
          'Where to?': 'Куда?',
          'Your search did not match any place.':
              'По данному запросу ничего не найдено.',
        },
      };
}
