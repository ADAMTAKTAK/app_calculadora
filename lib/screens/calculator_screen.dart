import 'package:flutter/material.dart';
import '../logic/distribution_models.dart';
// import '../logic/math_utils.dart'; // Descomenta si lo usas

class CalculatorScreen extends StatefulWidget {
  // Recibimos el tipo de distribución desde el menú
  final String distributionType;

  const CalculatorScreen({super.key, required this.distributionType});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // Estado
  late String _selectedDist; // Ahora es 'late' porque se inicializa en initState
  IntervalType _selectedInterval = IntervalType.xLteXi;
  
  // Controladores
  final TextEditingController _param1Controller = TextEditingController();
  final TextEditingController _param2Controller = TextEditingController();
  final TextEditingController _param3Controller = TextEditingController();
  final TextEditingController _xiController = TextEditingController();
  final TextEditingController _xjController = TextEditingController();

  double _result = 0.0;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Asignamos la distribución que nos pasaron desde el Menú
    _selectedDist = widget.distributionType;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedDist), // El título ahora es el nombre de la dist.
        backgroundColor: Colors.indigo,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // YA NO HAY SELECTOR DE DISTRIBUCIÓN AQUÍ
              
              Text("Parámetros:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildDynamicParameters(), 
              
              Divider(height: 40),
              
              Text("Calcular Probabilidad:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildIntervalSelector(),
              SizedBox(height: 10),
              _buildQueryInputs(),
              
              SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _calculateProbability,
                child: Text("CALCULAR", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
              
              SizedBox(height: 20),
              _buildResultCard(),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS AUXILIARES (Sin cambios mayores) ---

  // NOTA: He eliminado _buildDistributionSelector porque ya no se usa

  Widget _buildDynamicParameters() {
    switch (_selectedDist) {
      case 'Binomial':
        return Row(
          children: [
            Expanded(child: _buildInput(_param1Controller, 'n (Ensayos)', isInt: true, icon: Icons.repeat)),
            SizedBox(width: 10),
            Expanded(child: _buildInput(_param2Controller, 'p (Probabilidad)', icon: Icons.percent)),
          ],
        );
      case 'Poisson':
        return _buildInput(_param1Controller, 'λ (Lambda)', icon: Icons.timer);
      case 'Hipergeométrica':
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildInput(_param1Controller, 'N (Población)', isInt: true, icon: Icons.groups)),
                SizedBox(width: 10),
                Expanded(child: _buildInput(_param2Controller, 'K (Éxitos)', isInt: true, icon: Icons.check_circle)),
              ],
            ),
            SizedBox(height: 10),
            _buildInput(_param3Controller, 'n (Muestra)', isInt: true, icon: Icons.person_search),
          ],
        );
      case 'Normal':
        return Row(
          children: [
            Expanded(child: _buildInput(_param1Controller, 'μ (Media)', icon: Icons.center_focus_strong)),
            SizedBox(width: 10),
            Expanded(child: _buildInput(_param2Controller, 'σ (Desv. Std)', icon: Icons.waves)),
          ],
        );
      default:
        return Text("Error: Distribución desconocida");
    }
  }

  Widget _buildIntervalSelector() {
    final Map<IntervalType, String> labels = {
      IntervalType.xGtXi: 'P(x > xi)',
      IntervalType.xLtXi: 'P(x < xi)',
      IntervalType.xGteXi: 'P(x ≥ xi)',
      IntervalType.xLteXi: 'P(x ≤ xi)',
      IntervalType.betweenExclusive: 'P(xi < x < xj)',
      IntervalType.betweenInclusive: 'P(xi ≤ x ≤ xj)',
      IntervalType.betweenLeftInclusive: 'P(xi ≤ x < xj)',
      IntervalType.betweenRightInclusive: 'P(xi < x ≤ xj)',
    };

    return DropdownButtonFormField<IntervalType>(
      value: _selectedInterval,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Tipo de Probabilidad',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      items: IntervalType.values.map((IntervalType value) {
        return DropdownMenuItem<IntervalType>(
          value: value,
          child: Text(labels[value] ?? ''),
        );
      }).toList(),
      onChanged: (newValue) => setState(() => _selectedInterval = newValue!),
    );
  }

  Widget _buildQueryInputs() {
    bool requiresTwoInputs = _selectedInterval.toString().contains('between');
    return Row(
      children: [
        Expanded(child: _buildInput(_xiController, 'xi (Valor)', icon: Icons.input)),
        if (requiresTwoInputs) ...[
          SizedBox(width: 10),
          Expanded(child: _buildInput(_xjController, 'xj (Límite sup)', icon: Icons.input)),
        ]
      ],
    );
  }

  Widget _buildInput(TextEditingController controller, String label, {bool isInt = false, IconData? icon}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !isInt),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon ?? Icons.numbers, color: Colors.indigo),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      ),
    );
  }

  Widget _buildResultCard() {
    if (_errorMessage.isNotEmpty) {
      return Card(
        color: Colors.red.shade100,
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Text(_errorMessage, style: TextStyle(color: Colors.red.shade900)),
        ),
      );
    }
    return Card(
      color: Colors.indigo.shade50,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Probabilidad", style: TextStyle(color: Colors.indigo[900], fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text(
              "${(_result * 100).toStringAsFixed(4)}%", 
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.indigo)
            ),
            Text("Decimal: ${_result.toStringAsFixed(6)}", style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  // --- LÓGICA DE CÁLCULO (Igual que antes) ---
  void _calculateProbability() {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = '';
      try {
        if (_param1Controller.text.isEmpty) throw Exception("Falta parámetro 1");
        
        double p1 = double.parse(_param1Controller.text.replaceAll(',', '.'));
        double p2 = _param2Controller.text.isNotEmpty ? double.parse(_param2Controller.text.replaceAll(',', '.')) : 0;
        double p3 = _param3Controller.text.isNotEmpty ? double.parse(_param3Controller.text.replaceAll(',', '.')) : 0;

        ProbabilityDistribution dist;

        switch (_selectedDist) {
          case 'Binomial':
            dist = BinomialDistribution(n: p1.toInt(), p: p2);
            break;
          case 'Poisson':
            dist = PoissonDistribution(lambda: p1);
            break;
          case 'Hipergeométrica':
            dist = HypergeometricDistribution(N: p1.toInt(), K: p2.toInt(), n: p3.toInt());
            break;
          case 'Normal':
            dist = NormalDistribution(mu: p1, sigma: p2);
            break;
          default:
            throw Exception("Distribución no soportada");
        }

        if (_xiController.text.isEmpty) throw Exception("Falta xi");
        double xi = double.parse(_xiController.text.replaceAll(',', '.'));
        double xj = _xjController.text.isNotEmpty ? double.parse(_xjController.text.replaceAll(',', '.')) : 0;

        _result = dist.calculateQuery(_selectedInterval, xi, xj);
        
        if (_result < 0) _result = 0;
        if (_result > 1) _result = 1;

      } catch (e) {
        _errorMessage = e.toString().replaceAll("Exception: ", "");
      }
    });
  }
}