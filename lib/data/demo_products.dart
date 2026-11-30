import '../models/product.dart';

const demoProducts = <Product>[
  Product(
    id: 'demo-1',
    name: 'Laptop',
    description: 'A laptop computer for work and study.',
    price: 1500000,
    image: 'assets/images/laptop.jpg',
    category: 'Electronics',
    stock: 10,
  ),
  Product(
    id: 'demo-2',
    name: 'Smartphone',
    description: 'A smartphone with a high-quality camera.',
    price: 850000,
    image: 'assets/images/smartphone.jpg',
    category: 'Electronics',
    stock: 15,
  ),
  Product(
    id: 'demo-3',
    name: 'Shoes',
    description: 'Comfortable shoes for everyday use.',
    price: 120000,
    image: 'assets/images/shoes.jpg',
    category: 'Fashion',
    stock: 20,
  ),
];
