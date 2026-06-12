import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SLR Parser',
      home: ParserPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ParserPage extends StatefulWidget {
  const ParserPage({super.key});

  @override
  State<ParserPage> createState() => _ParserPageState();
}

class _ParserPageState extends State<ParserPage> {
  final TextEditingController _controller = TextEditingController();
  List steps = [];
  String result = "";

  Future<void> parseInput() async {
    try {
      final response = await http.post(
        Uri.parse("http://localhost:5000/parse"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"input": _controller.text}),
      );

      final data = jsonDecode(response.body);

      setState(() {
        steps = data["steps"];
        result = data["accepted"] ? "ACCEPTED ✅" : "REJECTED ❌";
      });
    } catch (e) {
      setState(() {
        result = "ERROR: Backend not reachable";
        steps = [];
      });
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SLR(1) Parser")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Grammar:\nE → T + E | T\nT → id",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: "Enter input string (e.g. cdd)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),

              ElevatedButton(onPressed: parseInput, child: const Text("Parse")),
              const SizedBox(height: 10),

              Text(result, style: const TextStyle(fontSize: 18)),
              const Divider(),

              // Parsing Steps
              SizedBox(
                height: 250,
                child: ListView.builder(
                  itemCount: steps.length,
                  itemBuilder: (context, index) {
                    final step = steps[index];
                    return ListTile(
                      title: Text("Stack: ${step['stack']}"),
                      subtitle: Text(
                        "Input: ${step['input']} | Action: ${step['action']}",
                      ),
                    );
                  },
                ),
              ),

              const Divider(),

              parsingTable(),
            ],
          ),
        ),
      ),
    );
  }
}

Widget parsingTable() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 20),
      const Text(
        "SLR(1) Parsing Table",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),

      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text("State")),
            DataColumn(label: Text("i")),
            DataColumn(label: Text("+")),
            DataColumn(label: Text("\$")),
            DataColumn(label: Text("E")),
            DataColumn(label: Text("T")),
          ],
          rows: const [
            DataRow(cells: [
              DataCell(Text("0")),
              DataCell(Text("s3")),
              DataCell(Text("-")),
              DataCell(Text("-")),
              DataCell(Text("1")),
              DataCell(Text("2")),
            ]),
            DataRow(cells: [
              DataCell(Text("1")),
              DataCell(Text("-")),
              DataCell(Text("-")),
              DataCell(Text("acc")),
              DataCell(Text("-")),
              DataCell(Text("-")),
            ]),
            DataRow(cells: [
              DataCell(Text("2")),
              DataCell(Text("-")),
              DataCell(Text("s4")),
              DataCell(Text("r2")),
              DataCell(Text("-")),
              DataCell(Text("-")),
            ]),
            DataRow(cells: [
              DataCell(Text("3")),
              DataCell(Text("r3")),
              DataCell(Text("r3")),
              DataCell(Text("r3")),
              DataCell(Text("-")),
              DataCell(Text("-")),
            ]),
            DataRow(cells: [
              DataCell(Text("4")),
              DataCell(Text("s3")),
              DataCell(Text("-")),
              DataCell(Text("-")),
              DataCell(Text("5")),
              DataCell(Text("2")),
            ]),
            DataRow(cells: [
              DataCell(Text("5")),
              DataCell(Text("-")),
              DataCell(Text("-")),
              DataCell(Text("r1")),
              DataCell(Text("-")),
              DataCell(Text("-")),
            ]),
          ],
        ),
      ),
    ],
  );
}
