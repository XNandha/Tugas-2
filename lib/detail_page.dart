import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/meal_model.dart';

class DetailPage extends StatefulWidget {
  final String idMeal;
  final String heroTag;
  
  const DetailPage({super.key, required this.idMeal, required this.heroTag});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Meal? _mealDetail;
  bool _isLoading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
    _checkFavorite();
  }

  Future<void> _fetchDetail() async {
    try {
      final response = await http.get(
        Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=${widget.idMeal}')
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final mealJson = data['meals'][0];
        setState(() {
          _mealDetail = Meal.fromJson(mealJson);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkFavorite() async {
    var box = Hive.box('favorites');
    setState(() {
      _isFavorite = box.containsKey(widget.idMeal);
    });
  }

  Future<void> _toggleFavorite() async {
    var box = Hive.box('favorites');

    if (_isFavorite) {
      await box.delete(widget.idMeal);
    } else {
      if (_mealDetail != null) {
        await box.put(widget.idMeal, json.encode(_mealDetail!.toJson()));
      }
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isFavorite ? 'Ditambahkan ke Favorite' : 'Dihapus dari Favorite'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  List<Widget> _buildIngredients() {
    List<Widget> widgets = [];
    if (_mealDetail == null) return widgets;

    for (String ingredientLine in _mealDetail!.ingredients) {
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6.0),
                child: Icon(Icons.check_circle, size: 16, color: Colors.deepOrange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ingredientLine,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ));
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _mealDetail == null
              ? const Center(child: Text('Gagal memuat data'))
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 300,
                      pinned: true,
                      backgroundColor: Colors.deepOrange,
                      iconTheme: const IconThemeData(color: Colors.white),
                      flexibleSpace: FlexibleSpaceBar(
                        background: Hero(
                          tag: widget.heroTag,
                          child: Image.network(
                            _mealDetail!.strMealThumb,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        transform: Matrix4.translationValues(0.0, -24.0, 0.0),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mealDetail!.strMeal,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.deepOrange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.category, size: 16, color: Colors.deepOrange),
                                        const SizedBox(width: 4),
                                        Text(
                                          _mealDetail!.strCategory ?? 'Unknown',
                                          style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.deepOrange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.public, size: 16, color: Colors.deepOrange),
                                        const SizedBox(width: 4),
                                        Text(
                                          _mealDetail!.strArea ?? 'Unknown',
                                          style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),
                              const Text(
                                'Ingredients',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  children: _buildIngredients(),
                                ),
                              ),
                              const SizedBox(height: 32),
                              const Text(
                                'Instructions',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _mealDetail!.strInstructions ?? 'Tidak ada instruksi',
                                style: const TextStyle(
                                  height: 1.8, 
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 48),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: _mealDetail != null ? FloatingActionButton(
        onPressed: _isLoading ? null : _toggleFavorite,
        backgroundColor: Colors.white,
        child: Icon(
          _isFavorite ? Icons.favorite : Icons.favorite_border,
          color: _isFavorite ? Colors.red : Colors.grey,
          size: 28,
        ),
      ) : null,
    );
  }
}
