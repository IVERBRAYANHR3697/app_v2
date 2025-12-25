
import 'package:ciber_parte_full/features/estados/viewmodel/estado_provider.dart';
import 'package:ciber_parte_full/features/partes/view_model/oficiales_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/core/storage/shared_provider.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

class NewParteScreen extends ConsumerStatefulWidget {
  final int? parteId; 
  const NewParteScreen( {this.parteId,super.key});

  @override
  ConsumerState<NewParteScreen> createState() => _NewParteScreenState();
}

class _NewParteScreenState extends ConsumerState<NewParteScreen> {
  bool _hasFetched = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final estadosState = ref.watch(estadosProvider);
    final userInfo = ref.watch(userInfoProvider).value;
    final oficialesState = ref.watch(oficialesProvider);

    if (userInfo == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final departamentoId = int.tryParse(userInfo['department_id'] ?? '');
    if (departamentoId == null) {
      return const Scaffold(
        body: Center(child: Text('ID del departamento inválido')),
      );
    }

    if (!_hasFetched) {
      _hasFetched = true;
      Future.microtask(() {
        ref.read(oficialesProvider.notifier).fetchOficiales(departamentoId);
        ref.read(estadosProvider.notifier).fetchEstados(departamentoId);
      });
    }

    ref.listen<OficialesState>(oficialesProvider, (previous, next) {
      if (previous?.isSaving == true && next.isSaving == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (next.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('❌ Error al guardar: ${next.error}'),
                backgroundColor: Colors.red,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Parte guardado correctamente'),
                backgroundColor: Colors.green,
              ),
            );
            context.go('/');
          }
        });
      }
    });

    final query = ref.watch(searchQueryProvider).toLowerCase();


    final filteredOficiales = oficialesState.oficiales.where((o) {
      final nombre = o.nombreCompleto.toLowerCase();
      return nombre.contains(query);
    }).toList();

    return Stack(
      children: [
        Scaffold(
          body: RefreshIndicator(
            onRefresh: () async {
              await ref
                  .read(oficialesProvider.notifier)
                  .fetchOficiales(departamentoId, force: true);
            },
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  actions: [
                    IconButton(
                      icon: const Icon(
                        Icons.add_box_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        context.push('/estados?departamentoId=$departamentoId');
                      },
                    ),
                  ],
                  iconTheme: const IconThemeData(color: Colors.white),
                  floating: true,
                  flexibleSpace: FlexibleSpaceBar(
                    centerTitle: true,
                    title: Text(
                      'Oficiales Dpto. $departamentoId',
                      style: textTheme.titleLarge!.copyWith(
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ),
                    background: Container(color: AppColors.azulAviacionOscuro),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar oficial por nombre',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) => ref
                          .read(searchQueryProvider.notifier)
                          .state = value,
                    ),
                  ),
                ),

                if (oficialesState.isLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (oficialesState.error != null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text('Error: ${oficialesState.error}'),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final oficial = filteredOficiales[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5.0,
                          vertical: 3.0,
                        ),
                        child: Card(
                          color: const Color.fromARGB(255, 219, 219, 219),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppColors.verdeBandera,
                                  child: Text(
                                    oficial.nombreCompleto
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: textTheme.titleMedium!.copyWith(
                                      color: Colors.white,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Card(
                                        elevation: 2,
                                        color: AppColors.azulAviacionOscuro,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: Text(
                                            oficial.nombreCompleto
                                                .toUpperCase(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.titleMedium!
                                                .copyWith(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      LayoutBuilder(
                                        builder: (context, constraints) {
                                          return ConstrainedBox(
                                            constraints: BoxConstraints(
                                              maxWidth: constraints.maxWidth,
                                            ),
                                            child: DropdownButtonFormField<int>(
                                              isExpanded: true,
                                              value: estadosState.isLoading ||
                                                      estadosState.estados
                                                          .isEmpty
                                                  ? null
                                                  : oficial.estadoId,
                                              hint: Text(
                                                'Seleccione un estado',
                                                style: textTheme.bodySmall!
                                                    .copyWith(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              onChanged: (value) {
                                                if (value != null) {
                                                  ref
                                                      .read(
                                                        oficialesProvider
                                                            .notifier,
                                                      )
                                                      .updateEstado(
                                                        oficial.id,
                                                        value,
                                                      );
                                                }
                                              },
                                              items: estadosState.isLoading
                                                  ? []
                                                  : estadosState.estados.map(
                                                      (estado) {
                                                      return DropdownMenuItem<
                                                          int>(
                                                        value: estado.id,
                                                        child: Text(
                                                          estado.nombre,
                                                          style: textTheme
                                                              .bodySmall!
                                                              .copyWith(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                      );
                                                    }).toList(),
                                              decoration: InputDecoration(
                                                labelText: 'Estado',
                                                filled: false,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 4,
                                                  vertical: 4,
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: AppColors
                                                        .azulAviacionOscuro,
                                                  ),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: BorderSide(
                                                    color: Theme.of(
                                                      context,
                                                    ).primaryColor,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }, childCount: filteredOficiales.length),
                  ),
              ],
            ),
          ),
          floatingActionButton: userInfo['role'] == 'comand'
          ? null
          : FloatingActionButton.extended(
            backgroundColor: AppColors.azulAviacionOscuro,
            onPressed: oficialesState.isSaving
                ? null
                : () async {
                    final notifier = ref.read(oficialesProvider.notifier);
                    try {
                      if (widget.parteId == null) {
                        await notifier.guardarParte(departamentoId);
                      } else {
                        await notifier.actualizarParte(
                          parteId: widget.parteId!,
                          departamentoId: departamentoId,
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  },
            icon: const Icon(Icons.save_outlined, color: Colors.white),
            label: Text(
              'Guardar',
              style: textTheme.bodyLarge!.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ),
        if (oficialesState.isSaving)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
