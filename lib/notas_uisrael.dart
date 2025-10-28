import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NotasUISRAELPage extends StatefulWidget {
  const NotasUISRAELPage({super.key});
  @override
  State<NotasUISRAELPage> createState() => _NotasUISRAELPageState();
}

class _NotasUISRAELPageState extends State<NotasUISRAELPage> {
  // Picker de 5 compañeros
  final _companeros = const [
    'Robinson Logroño',
    'Camila Torres',
    'Jorge Pérez',
    'María López',
    'Daniel Ruiz',
  ];
  String? _estudianteSel;

  // Fecha
  DateTime? _fecha;

  // TextFields
  final _seg1 = TextEditingController();
  final _exa1 = TextEditingController();
  final _seg2 = TextEditingController();
  final _exa2 = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _seg1.dispose();
    _exa1.dispose();
    _seg2.dispose();
    _exa2.dispose();
    super.dispose();
  }

  // Validador 0..10 (acepta coma o punto)
  double _parse(String v) => double.tryParse(v.replaceAll(',', '.')) ?? -1;
  String? _valNota(String? v) {
    if (v == null || v.trim().isEmpty) return 'Requerido';
    final n = _parse(v.trim());
    if (n < 0) return 'Número inválido';
    if (n < 0 || n > 10) return 'Debe estar entre 0 y 10';
    return null;
  }

  void _pickFecha() async {
    final now = DateTime.now();
    final f = await showDatePicker(
      context: context,
      initialDate: _fecha ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (f != null) setState(() => _fecha = f);
  }

  void _calcular() {
    if (_estudianteSel == null) {
      _toast('Selecciona un estudiante.');
      return;
    }
    if (_fecha == null) {
      _toast('Selecciona una fecha.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final seg1 = _parse(_seg1.text);
    final exa1 = _parse(_exa1.text);
    final seg2 = _parse(_seg2.text);
    final exa2 = _parse(_exa2.text);

    // Ponderaciones del enunciado
    final parcial1 = (seg1 * 0.3) + (exa1 * 0.2);
    final parcial2 = (seg2 * 0.3) + (exa2 * 0.2);
    final notaFinal = parcial1 + parcial2;

    String estado;
    if (notaFinal >= 7.0) {
      estado = 'APROBADO';
    } else if (notaFinal >= 5.0 && notaFinal <= 6.9) {
      estado = 'COMPLEMENTARIO';
    } else {
      estado = 'REPROBADO';
    }

    final fechaFmt =
        '${_fecha!.day.toString().padLeft(2, '0')}/'
        '${_fecha!.month.toString().padLeft(2, '0')}/${_fecha!.year}';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Resultados'),
        content: Text(
          'Nombre: $_estudianteSel\n'
          'Fecha: $fechaFmt\n'
          'Nota Parcial 1: ${parcial1.toStringAsFixed(2)}\n'
          'Nota Parcial 2: ${parcial2.toStringAsFixed(2)}\n'
          'Nota Final: ${notaFinal.toStringAsFixed(2)}\n'
          'Estado: $estado',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inputFmt = <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Cálculo de Notas'), centerTitle: true),
      body: Stack(
        children: [
          // Fondo
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF102A43),
                  Color.lerp(const Color(0xFF102A43), cs.primary, .35)!,
                ],
              ),
            ),
          ),
          Positioned(
            top: -120,
            left: -60,
            child: _blob(cs.primary.withOpacity(.35), 240),
          ),
          Positioned(
            bottom: -120,
            right: -40,
            child: _blob(cs.tertiary.withOpacity(.25), 280),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _glass(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Picker estudiante y fecha
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _estudianteSel,
                              decoration: const InputDecoration(
                                labelText: 'Estudiante',
                              ),
                              items: _companeros
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _estudianteSel = v),
                              validator: (v) => v == null ? 'Seleccione' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: _pickFecha,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Fecha',
                                ),
                                child: Text(
                                  _fecha == null
                                      ? 'Seleccionar...'
                                      : '${_fecha!.day.toString().padLeft(2, '0')}/'
                                            '${_fecha!.month.toString().padLeft(2, '0')}/${_fecha!.year}',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Parcial 1
                      _titulo('Parcial 1'),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _seg1,
                              decoration: const InputDecoration(
                                labelText: 'Seguimiento 1 (0–10, *0.3)',
                              ),
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: inputFmt,
                              validator: _valNota,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _exa1,
                              decoration: const InputDecoration(
                                labelText: 'Examen 1 (0–10, *0.2)',
                              ),
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: inputFmt,
                              validator: _valNota,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Parcial 2
                      _titulo('Parcial 2'),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _seg2,
                              decoration: const InputDecoration(
                                labelText: 'Seguimiento 2 (0–10, *0.3)',
                              ),
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: inputFmt,
                              validator: _valNota,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _exa2,
                              decoration: const InputDecoration(
                                labelText: 'Examen 2 (0–10, *0.2)',
                              ),
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: inputFmt,
                              validator: _valNota,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _calcular,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Calcular',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _titulo(String t) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        t,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
  );

  Widget _glass({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(.18)),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(.10),
                Colors.white.withOpacity(.02),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _blob(Color c, double s) => AnimatedContainer(
    duration: const Duration(seconds: 5),
    curve: Curves.easeInOut,
    width: s,
    height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: c, blurRadius: 160, spreadRadius: 40)],
    ),
  );
}
