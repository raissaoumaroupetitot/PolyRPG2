import 'package:client_leger/interfaces/game-objects.dart';
import 'package:client_leger/utils/enums/item-type.dart';

List<GameObject> gameItems = [
  GameObject(
    id: ItemType.Trident.value,
    name: 'Trident de Poséidon',
    image: './assets/images/objects/poseidon-trident.jpg',
    description:
        "S'il vous reste un point d'action à la fin de votre tour, gagnez-en un à votre prochain tour, jusqu'à un maximum de 2.",
  ),
  GameObject(
    id: ItemType.Armor.value,
    name: "Armure d'Achilles",
    image: './assets/images/objects/armor-of-achilles.jpg',
    description: '+2 attaque, si votre attaque est bloquée, prenez 1 dégat.',
  ),
  GameObject(
    id: ItemType.Sandal.value,
    name: 'Sandales ailées',
    image: './assets/images/objects/winged-sandals.jpg',
    description: 'x2 rapidité et réduit les points de vie maximaux de 1.',
  ),
  GameObject(
    id: ItemType.Lightning.value,
    name: 'Foudre de Zeus',
    image: './assets/images/objects/zeus-lightning.jpg',
    description: 'x2 attaque et réduit la défense de 2 et la vie de 1.',
  ),
  GameObject(
    id: ItemType.Xiphos.value,
    name: 'Xiphos',
    image: './assets/images/objects/xiphos.jpg',
    description:
        "Si vous avez moins de 50% de points de vie, votre adversaire perd 1 de défense et vous gagnez 2 d'attaque.",
  ),
  GameObject(
    id: ItemType.Kunee.value,
    name: 'Kunée',
    image: './assets/images/objects/helm-of-darkness.jpg',
    description:
        'Permet de traverser les murs, ils sont considérés comme des tuiles avec un coût de 1.',
  ),
  GameObject(
    id: ItemType.Random.value,
    name: 'Random Item',
    image: './assets/images/objects/dice.jpg',
    description: 'Ajoute un item aléatoire',
  ),
  GameObject(
    id: ItemType.Spawn.value,
    name: 'Point de départ',
    image: './assets/images/objects/tree.jpg',
    description: 'Désigne le point de départ du joueur',
  ),

  GameObject(
    id: ItemType.Flag.value,
    name: 'Aphrodite',
    image: './assets/images/objects/flag.jpg',
    description: 'Photo de Hestia',
  ),
];
