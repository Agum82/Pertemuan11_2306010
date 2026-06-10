import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../models/product_model.dart'; 
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState(); 
}

class _HomePageState extends State<HomePage> {
  // Inisialisasi variabel penampung daftar produk
  List<ProductModel> products = []; 

  @override
  void initState() {
    super.initState();
    loadProducts(); // Memuat produk saat aplikasi dibuka 
  }

  // Method untuk memuat data produk dari SharedPreferences
  Future<void> loadProducts() async { 
    final prefs = await SharedPreferences.getInstance(); 
    List<String> productList = prefs.getStringList('products') ?? []; 
    setState(() {
      products = productList
          .map((item) => ProductModel.fromJson(item))
          .toList(); 
    });
  } 

  // Method untuk menyimpan daftar produk ke SharedPreferences
  Future<void> saveProducts() async { 
    final prefs = await SharedPreferences.getInstance(); 
    List<String> productList = products.map((item) => item.toJson()).toList(); 
    await prefs.setStringList('products', productList); // [cite: 109]
  } 

  // Method untuk menambah produk baru
  Future<void> addProduct(ProductModel product) async { 
    setState(() {
      products.add(product); 
    });
    await saveProducts(); 
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk berhasil ditambahkan")), 
      ); 
    }
  } 

  // Method untuk mengedit/update produk
  Future<void> updateProduct(int index, ProductModel product) async { 
    setState(() {
      products[index] = product; 
    }); 
    await saveProducts(); 
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk berhasil diperbarui")),
      );
    }
  } 

  // Method untuk menghapus produk
  Future<void> deleteProduct(int index) async { 
    setState(() {
      products.removeAt(index);
    });
    await saveProducts();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk berhasil dihapus")), 
      ); 
    }
  } 

  // Menampilkan Form Dialog Tambah / Edit Data
  void showForm([ProductModel? product, int? index]) { 
    TextEditingController nameController =
        TextEditingController(text: product?.name ?? "");
    TextEditingController descriptionController =
        TextEditingController(text: product?.description ?? ""); 
    TextEditingController priceController =
        TextEditingController(text: product?.price.toString() ?? ""); 

    showDialog(
      context: context,
      builder: (_) => AlertDialog( 
        title: Text(product == null ? "Tambah Produk" : "Edit Produk"),
        content: Column( 
          mainAxisSize: MainAxisSize.min, 
          children: [ 
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Deskripsi"), 
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: "Harga"), 
              keyboardType: TextInputType.number, 
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isEmpty || priceController.text.isEmpty) return;
              
              final newProduct = ProductModel(
                name: nameController.text,
                description: descriptionController.text,
                price: int.parse(priceController.text),
              );

              if (product == null) {
                addProduct(newProduct); 
              } else {
                updateProduct(index!, newProduct); 
              }
              Navigator.pop(context); 
            },
            child: const Text("Simpan"), 
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // KOTAK PROFILE HEADER
              Container(
                height: 100,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],

                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(
                        "https://picsum.photos/id/64/4326/2884",
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Hai, Selamat Datang!",
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Text(
                                authProvider.username,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified,
                                color: Colors.green,
                                size: 20,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await context.read<AuthProvider>().logout();
                        if (context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginPage()),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.logout,
                          size: 28,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // (List View) Daftar Produk
              Expanded( 
                child: products.isEmpty 
                    ? const Center(child: Text("Belum ada produk")) 
                    : ListView.builder( 
                        itemCount: products.length, 
                        itemBuilder: (context, index) { 
                          final product = products[index]; 
                          return Card( 
                            margin: const EdgeInsets.only(bottom: 12), 
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: ListTile( 
                              contentPadding: const EdgeInsets.all(15),
                              title: Text(
                                product.name, 
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start, 
                                children: [ 
                                  const SizedBox(height: 5), 
                                  Text("Rp ${product.price}"), 
                                  const SizedBox(height: 5), 
                                  Text(product.description), 
                                ],
                              ),
                              // Tombol Edit di Sebelah Kiri 
                              leading: IconButton( 
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () => showForm(product, index), 
                              ),
                              // Tombol Hapus di Sebelah Kanan 
                              trailing: IconButton( 
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red, 
                                ),
                                onPressed: () => deleteProduct(index), 
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      // Tombol Floating Action Button untuk memicu Form Tambah Produk baru
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}