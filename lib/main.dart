import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'firebase_config.dart';
import 'firestone_service.dart';


void main() async {
 WidgetsFlutterBinding.ensureInitialized();
 await Firebase.initializeApp(options: firebaseConfig);
 runApp(const MyApp());
}

class MyApp extends StatelessWidget {
    const MyApp({super.key});
    @override
    Widget build(BuildContext context) {
    return MaterialApp(
    title: 'Contacts App',
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
    home: const ContactsPage(),
     );
    }
}

class ContactsPage extends StatefulWidget {
    const ContactsPage({super.key});
    @override
    State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final FirestoneService _service = FirestoneService();

  // Función para mostrar el diálogo de añadir/editar contacto
  Future<void> _showContactDialog({DocumentSnapshot? doc}) async {
    final isEditing = doc != null;
    
    // Inicializar controladores con datos existentes si estamos editando
    final nameController = TextEditingController(text: isEditing ? (doc.data() as Map<String, dynamic>)['name'] : '');
    final phoneController = TextEditingController(text: isEditing ? (doc.data() as Map<String, dynamic>)['phone'] : '');
    final emailController = TextEditingController(text: isEditing ? (doc.data() as Map<String, dynamic>)['email'] : '');
    bool isFavorite = isEditing ? (doc.data() as Map<String, dynamic>)['favorite'] ?? false : false;

    await showDialog(
      context: context,
      builder: (context) {
       
        return StatefulBuilder(
          builder: (context, setStateSB) {
            return AlertDialog(
              title: Text(isEditing ? 'Editar Contacto' : 'Nuevo Contacto'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    TextField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Teléfono'),
                      keyboardType: TextInputType.phone,
                    ),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Correo Electrónico'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    Row(
                      children: [
                        const Text('Favorito:'),
                        Checkbox(
                          value: isFavorite,
                          onChanged: (bool? newValue) {
                            setStateSB(() { // Actualiza el estado dentro del diálogo
                              isFavorite = newValue ?? false;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Cancelar')
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final phone = phoneController.text.trim();
                    final email = emailController.text.trim();

                    if (name.isNotEmpty && phone.isNotEmpty) {
                      if (isEditing) {
                        await _service.updateContact(
                          doc.id, 
                          name, 
                          phone, 
                          email, 
                          isFavorite
                        );
                      } else {
                        await _service.addContact(
                          name, 
                          phone, 
                          email, 
                          isFavorite
                        );
                      }
                      Navigator.pop(context);
                    }
                  }, 
                  child: Text(isEditing ? 'Guardar' : 'Crear')
                ),
              ],
            );
          },
        );
      },
    );
  }


  void _showContactDetails(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final name = data['name'] ?? 'N/A';
    final phone = data['phone'] ?? 'N/A';
    final email = data['email'] ?? 'N/A';
    final isFavorite = data['favorite'] ?? false;
    final timestamp = data['createdAt'] as Timestamp?;
    
    String formattedDate = 'Fecha N/A';
    if (timestamp != null) {
      DateTime date = timestamp.toDate();
      formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
    
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Icon(
                    isFavorite ? Icons.star : Icons.star_border,
                    color: isFavorite ? Colors.amber : Colors.grey,
                  ),
                ],
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Teléfono'),
                subtitle: Text(phone),
              ),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Correo Electrónico'),
                subtitle: Text(email),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 15.0, top: 10),
                child: Text(
                  'Registrado el: $formattedDate',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

           @override
           Widget build(BuildContext context) {
           return Scaffold(
           appBar: AppBar(title: const Text('Mis Contactos')),
           body: StreamBuilder<QuerySnapshot>(
           stream: _service.getContactsStream(),
           builder: (context, snapshot) {
           if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
           }
           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Aún no tienes contactos. ¡Agrega uno!'));
           }
           
           final contacts = snapshot.data!.docs;

           return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, i) {
           final doc = contacts[i];
           final data = doc.data() as Map<String, dynamic>?;
              
              if (data == null) return const SizedBox.shrink();

                 final name = data['name'] as String? ?? 'Contacto sin nombre';
              final isFavorite = data['favorite'] as bool? ?? false;

                 return ListTile(
                leading: CircleAvatar(child: Text(name[0].toUpperCase())),
                 title: Text(name),
             
                subtitle: Text(data['phone'] ?? data['email'] ?? 'Sin datos'),
                
                
                 trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.star : Icons.star_border, 
                        color: isFavorite ? Colors.amber : Colors.grey,
                      ),
                      onPressed: () => _service.toggleFavoriteStatus(doc.id, isFavorite),
                    ),
                    
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showContactDialog(doc: doc),
                    ),
                   
                    IconButton(
 icon: const Icon(Icons.delete, color: Colors.red),
 onPressed: () => _service.deleteContact(doc.id),
 ),
                  ],
                ),
                // Requisito funcional: al dar clic en un contacto aparecerán los demás detalles
  onTap: () => _showContactDetails(doc),
 );
 },
  );
  },
 ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showContactDialog(),
        child: const Icon(Icons.person_add),
      ),
 );
 }
}