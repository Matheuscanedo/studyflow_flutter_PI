// screens/disciplina.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/db_service.dart';
import '../theme.dart';

class DisciplineScreen extends StatefulWidget {
  const DisciplineScreen({super.key});

  @override
  State<DisciplineScreen> createState() => _DisciplineScreenState();
}

class _DisciplineScreenState extends State<DisciplineScreen> {
  final TextEditingController _nameController = TextEditingController();

  void _addDiscipline() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Digite o nome da disciplina")),
      );
      return;
    }

    Provider.of<DBService>(context, listen: false).addDiscipline(name);

    _nameController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Disciplina '$name' cadastrada!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cadastrar Disciplina 📚"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nome da disciplina",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book_outlined),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addDiscipline,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text("Adicionar Disciplina"),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: textColorLight,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Disciplinas cadastradas:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Consumer<DBService>(
                builder: (context, db, child) {
                  final disciplines = db.disciplines;
                  if (disciplines.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bookmark_remove_outlined, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text("Nenhuma disciplina cadastrada."),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: disciplines.length,
                    itemBuilder: (_, index) {
                      final disc = disciplines[index];
                      return ListTile(
                        leading: const Icon(Icons.book_outlined, color: Colors.indigo),
                        title: Text(disc),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => db.removeDiscipline(disc),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}