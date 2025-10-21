import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

const url = 'https://api.hgbrasil.com/finance?key=6ab3390d';

Future<Map> getData() async {
  http.Response response = await http.get(Uri.parse(url));
  return json.decode(response.body);
}

void main() {
  runApp(MaterialApp(home: Home()));
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  TextEditingController brlController = TextEditingController();
  TextEditingController usdController = TextEditingController();
  TextEditingController eurController = TextEditingController();

  late double dollar;
  late double eur;

  void clearAll(){
    brlController.text = '';
    usdController.text = '';
    eurController.text = '';
  }
  void brlOnChanged(String value){
    if(value.isEmpty) {
      clearAll();
      return;
    }
    double real = double.parse(value);
    usdController.text = (real / dollar).toStringAsFixed(2);
    eurController.text = (real / eur).toStringAsFixed(2);
  }

  void usdOnChanged(String value){
    if(value.isEmpty) {
      clearAll();
      return;
    }
    double dollar = double.parse(value);
    brlController.text = (dollar * this.dollar).toStringAsFixed(2);
    eurController.text = ((dollar * this.dollar) / eur).toStringAsFixed(2);
  }

  void eurOnChanged(String value) {
    if(value.isEmpty) {
      clearAll();
      return;
    }
    double eur = double.parse(value);
    brlController.text = (eur * this.eur).toStringAsFixed(2);
    usdController.text = ((eur * this.eur)/dollar).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('💰 Currency Converter 💰'),
        centerTitle: true,
        backgroundColor: Color(0xFFF3D915),
        elevation: 5,
        shadowColor: Colors.black,
      ),
      body: FutureBuilder<Map>(
        future: getData(),
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.none:
            case ConnectionState.waiting:
              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(color: Color(0xFF1A1C27)),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFF3D915),
                    backgroundColor: Color(0xFF1A1C27),
                  ),
                ),
              );
            default:
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Erro ao carregar os dados :/',
                    style: TextStyle(color: Color(0xFFF3D915)),
                  ),
                );
              } else {
                dollar = snapshot.data!["results"]["currencies"]["USD"]["buy"];
                eur = snapshot.data!["results"]["currencies"]["EUR"]["buy"];
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(color: Color(0xFF1A1C27)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        spacing: 13,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Icon(
                              Icons.monetization_on,
                              size: 150,
                              color: Color(0xFFF3D915),
                            ),
                          ),
                          buildInputText('BRL', 'R\$ ', brlController, brlOnChanged),
                          buildInputText('USD', 'US\$ ', usdController, usdOnChanged),
                          buildInputText('EUR', '€ ', eurController, eurOnChanged),
                        ],
                      ),
                    ),
                  ],
                );
              }
          }
        },
      ),
    );
  }
}

Widget buildInputText(
  String label,
  String prefix,
  TextEditingController controller,
  Function func,
) {
  return TextField(
    controller: controller,
    onChanged: (value) => func(value),
    inputFormatters: [CurrencyTextInputFormatter.currency(symbol: '', turnOffGrouping: true)],
    style: TextStyle(color: Color(0xFFF3D915)),
    keyboardType: TextInputType.number,
    cursorColor: Color(0xFFF3D915),
    decoration: InputDecoration(
      prefixText: prefix,
      prefixStyle: TextStyle(color: Color(0xFFF3D915), fontSize: 16),
      labelText: label,
      labelStyle: TextStyle(color: Color(0xFFF3D915)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFF3D915), width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFF3D915), width: 2),
      ),
    ),
  );
}
