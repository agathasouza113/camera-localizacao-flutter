import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perfil com Foto e Localização',
      home: const TelaPerfil(),
    ); // MaterialApp
  }
}

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({super.key});

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil> {
  File? foto;
  String localizacao = 'Localização não obtida';
  bool localizacaoObtida = false;

  // Desafio 1: um único método que recebe a origem da imagem
  // (câmera ou galeria), evitando duplicar código.
  Future<void> escolherFoto(ImageSource origem) async {
    final picker = ImagePicker();
    final imagem = await picker.pickImage(source: origem);

    if (imagem != null) {
      setState(() {
        foto = File(imagem.path);
      });
    }
  }

  Future<void> obterLocalizacao() async {
    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    Position posicao = await Geolocator.getCurrentPosition();

    // Desafio 2: formatando com 4 casas decimais
    setState(() {
      localizacao =
          'Latitude: ${posicao.latitude.toStringAsFixed(4)}\n'
          'Longitude: ${posicao.longitude.toStringAsFixed(4)}';
      localizacaoObtida = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Perfil com Foto e Localização',
        ),
      ), // AppBar
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundImage: foto != null ? FileImage(foto!) : null,
                child: foto == null
                    ? const Icon(
                        Icons.person,
                        size: 60,
                      )
                    : null,
              ),
              const SizedBox(
                height: 16,
              ),
              ElevatedButton(
                onPressed: () => escolherFoto(ImageSource.camera),
                child: const Text(
                  'Tirar foto',
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              // Desafio 1: botão para escolher foto da galeria
              ElevatedButton(
                onPressed: () => escolherFoto(ImageSource.gallery),
                child: const Text(
                  'Escolher da galeria',
                ),
              ),
              const SizedBox(
                height: 24,
              ),
              // Desafio 3: ícone diferente enquanto a localização
              // ainda não foi obtida
              Icon(
                localizacaoObtida ? Icons.location_on : Icons.location_off,
                size: 32,
                color: localizacaoObtida ? Colors.green : Colors.grey,
              ),
              const SizedBox(
                height: 8,
              ),
              Text(
                localizacao,
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 16,
              ),
              ElevatedButton(
                onPressed: obterLocalizacao,
                child: const Text(
                  'Usar minha localização',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}