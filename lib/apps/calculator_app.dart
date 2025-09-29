import 'package:flutter/material.dart';

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  String _display = '0';
  double? _first;
  String? _op;

  void _enter(String v) {
    setState(() {
      if (_display == '0') {
        _display = v;
      } else {
        _display += v;
      }
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _first = null;
      _op = null;
    });
  }

  void _setOp(String op) {
    _first = double.tryParse(_display);
    _op = op;
    _display = '0';
    setState(() {});
  }

  void _calc() {
    final second = double.tryParse(_display) ?? 0.0;
    double result = second;
    if (_first != null && _op != null) {
      switch (_op) {
        case '+':
          result = _first! + second;
          break;
        case '-':
          result = _first! - second;
          break;
        case '×':
        case '*':
          result = _first! * second;
          break;
        case '÷':
        case '/':
          result = second == 0 ? 0 : _first! / second;
          break;
      }
    }
    setState(() {
      _display = result.toString();
      _first = null;
      _op = null;
    });
  }

  Widget _btn(String label, {Color? color, void Function()? onTap}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 20)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('電卓')),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(16),
              child: Text(_display, style: const TextStyle(fontSize: 48)),
            ),
          ),
          Column(
            children: [
              Row(children: [
                _btn('7', onTap: () => _enter('7')),
                _btn('8', onTap: () => _enter('8')),
                _btn('9', onTap: () => _enter('9')),
                _btn('÷', color: Colors.orange, onTap: () => _setOp('/')),
              ]),
              Row(children: [
                _btn('4', onTap: () => _enter('4')),
                _btn('5', onTap: () => _enter('5')),
                _btn('6', onTap: () => _enter('6')),
                _btn('×', color: Colors.orange, onTap: () => _setOp('*')),
              ]),
              Row(children: [
                _btn('1', onTap: () => _enter('1')),
                _btn('2', onTap: () => _enter('2')),
                _btn('3', onTap: () => _enter('3')),
                _btn('-', color: Colors.orange, onTap: () => _setOp('-')),
              ]),
              Row(children: [
                _btn('0', onTap: () => _enter('0')),
                _btn('.', onTap: () => _enter('.')),
                _btn('C', color: Colors.grey, onTap: _clear),
                _btn('+', color: Colors.orange, onTap: () => _setOp('+')),
              ]),
              Row(children: [
                _btn('=', color: Colors.blueAccent, onTap: _calc),
              ])
            ],
          )
        ],
      ),
    );
  }
}
