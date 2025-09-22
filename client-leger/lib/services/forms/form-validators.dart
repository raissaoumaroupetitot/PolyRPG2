typedef Validator = String? Function();

class FormValidators {
  static String? validateAvatarSelected(bool selected) {
    return !selected ? "Veuillez sélectionner un avatar" : null;
  }

  static String? runAll(List<Validator> validators) {
    for (final validator in validators) {
      final error = validator();
      if (error != null) return error;
    }
    return null;
  }

  static String? validateStats({
    required bool isSpeedOrLifeSelected,
    required bool isAttackOrDefenseSelected,
  }) {
    if (!isSpeedOrLifeSelected || !isAttackOrDefenseSelected) {
      return "Veuillez sélectionner les valeurs des attributs souhaités";
    }
    return null;
  }
}
