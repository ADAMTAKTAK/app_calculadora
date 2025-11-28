import 'package:flutter/material.dart';
import 'calculator_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, dynamic>> menuItems = const [
    {
      'title': 'Binomial',
      'icon': Icons.repeat,
      'color': Colors.blueAccent,
      'desc': 'n ensayos, p probabilidad'
    },
    {
      'title': 'Poisson',
      'icon': Icons.timer,
      'color': Colors.orangeAccent,
      'desc': 'Eventos por tiempo'
    },
    {
      'title': 'Hipergeométrica',
      'icon': Icons.groups,
      'color': Colors.green,
      'desc': 'Sin reemplazo'
    },
    {
      'title': 'Normal',
      'icon': Icons.waves,
      'color': Colors.purpleAccent,
      'desc': 'Campana de Gauss'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Distribuciones'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[200],
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            SizedBox(height: 20),
            Text(
              "Selecciona una distribución",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo[900]),
            ),
            SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 columnas
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.1, // Relación de aspecto de las tarjetas
                ),
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  return _buildMenuCard(context, menuItems[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        // NAVEGACIÓN: Aquí pasamos el nombre de la distribución a la siguiente pantalla
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CalculatorScreen(distributionType: item['title']),
          ),
        );
      },
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: item['color'].withOpacity(0.2),
              child: Icon(item['icon'], size: 30, color: item['color']),
            ),
            SizedBox(height: 15),
            Text(
              item['title'],
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]),
            ),
            SizedBox(height: 5),
            Text(
              item['desc'],
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}