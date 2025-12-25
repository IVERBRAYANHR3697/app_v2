import 'package:animate_do/animate_do.dart';
import 'package:ciber_parte_full/config/theme/colors.dart';
import 'package:ciber_parte_full/core/storage/shared_provider.dart';
import 'package:ciber_parte_full/features/partes/view_model/parte_provider.dart';
import 'package:ciber_parte_full/features/shared/widgets/filter_date_chip.dart';
import 'package:ciber_parte_full/features/shared/widgets/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class PartesScreen extends ConsumerStatefulWidget {
  const PartesScreen({super.key});

  @override
  ConsumerState<PartesScreen> createState() => _PartesScreenState();
}

class _PartesScreenState extends ConsumerState<PartesScreen> {
  late DateTime _fechaSeleccionada;

  @override
  void initState() {
    super.initState();
    _fechaSeleccionada = DateTime.now();
  }

  void _onFechaSeleccionada(DateTime fecha, int departamentoId) {
    if (_fechaSeleccionada == fecha) return;
    setState(() => _fechaSeleccionada = fecha);

    ref
        .read(partesFechaProvider.notifier)
        .fetchPartesPorFecha(fecha, departamentoId, force: true);
  }

  @override
  Widget build(BuildContext context) {
    final userInfoAsync = ref.watch(userInfoProvider);

    return userInfoAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) =>
          Scaffold(body: Center(child: Text('Error al cargar datos: $err'))),
      data: (userInfo) {
        final deptIdStr = userInfo['department_id'];
        if (deptIdStr == null || deptIdStr.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Falta el department_id en preferencias')),
          );
        }

        final int departamentoId = int.parse(deptIdStr);
        final bool isComand = (userInfo['role'] == 'comand');

        final state = ref.watch(partesFechaProvider);
        final textTheme = Theme.of(context).textTheme;
        final scaffoldKey = GlobalKey<ScaffoldState>();

        return Scaffold(
          drawer: SideMenu(scaffoldKey: scaffoldKey),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                iconTheme: const IconThemeData(color: Colors.white),
                floating: true,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: Text(
                    'Partes',
                    style: textTheme.titleLarge!.copyWith(
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                  background: Container(color: AppColors.azulAviacionOscuro),
                ),
                actions: [
                  (userInfo['role'] == 'comand')
                      ? const SizedBox()
                      : IconButton(
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                          ),
                          onPressed: () => context.push('/detection'),
                        ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(10.0),
                sliver: SliverToBoxAdapter(
                  child: FechaSelectorChips(
                    onFechaSeleccionada: (fecha) =>
                        _onFechaSeleccionada(fecha, departamentoId),
                  ),
                ),
              ),
              if (state.isLoading)
                const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.partes.isEmpty)
                SliverToBoxAdapter(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Lottie.asset(
                          'assets/no_data.json',
                          width: 180,
                          height: 180,
                          repeat: true,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'No hay partes para esta fecha',
                          style: textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final parte = state.partes[index];
                    final diaSemana = _nombreDia(parte.date);

                    return FadeIn(
                      duration: const Duration(milliseconds: 500),
                      key: ValueKey(parte.id),
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            width: 1,
                            color: const Color.fromARGB(255, 39, 47, 146),
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade50,
                                Colors.blue.shade100.withOpacity(0.3),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                size: 40,
                                Icons.verified,
                                color: parte.verify ? Colors.blue : Colors.grey,
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  switch (value) {
                                    case 'ver':
                                      context.push(
                                        '/parte/${parte.id}/resumen',
                                        extra: parte.approved,
                                      );
                                      break;
                                    case 'detallado':
                                      context.push(
                                        '/parte/${parte.id}/detallado',
                                      );
                                      break;
                                    case 'editar':
                                      context.push('/new-parte/${parte.id}');
                                      break;
                                  }
                                },
                                itemBuilder: (context) {
                                  final List<PopupMenuEntry<String>> items = [
                                    PopupMenuItem(
                                      value: 'ver',
                                      child: Text('Ver parte'),
                                    ),
                                    PopupMenuItem(
                                      value: 'detallado',
                                      child: Text('Parte detallado'),
                                    ),
                                  ];

                                  if (userInfo?['role'] != 'comand') {
                                    items.add(
                                      PopupMenuItem(
                                        value: 'editar',
                                        child: Text('Editar parte'),
                                      ),
                                    );
                                  }

                                  return items;
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade700,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    diaSemana.toUpperCase(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              Text(
                                parte.date,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey.shade800,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),

                              if (isComand)
                                Text(
                                  parte.approved
                                      ? 'Aprobado ✅'
                                      : 'Pendiente de aprobación',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: parte.approved
                                        ? Colors.green.shade700
                                        : Colors.orange.shade700,
                                  ),
                                  textAlign: TextAlign.center,
                                ),

                              if (isComand)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Switch.adaptive(
                                    activeColor: Colors.green,
                                    value: parte.approved,
                                    onChanged: (bool value) async {
                                      try {
                                        await ref
                                            .read(partesFechaProvider.notifier)
                                            .updateApproved(
                                              parteId: parte.id,
                                              approved: value,
                                            );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              value
                                                  ? 'Parte aprobado correctamente'
                                                  : 'Aprobación del parte desactivada',
                                            ),
                                            backgroundColor: value
                                                ? Colors.green
                                                : Colors.red,
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Error al actualizar: $e',
                                            ),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }, childCount: state.partes.length),
                ),
            ],
          ),
          floatingActionButton:
              (userInfo['role'] == 'comand' || state.partes.length >= 5)
              ? null
              : FloatingActionButton.extended(
                  backgroundColor: AppColors.azulAviacionOscuro,
                  onPressed: () async {
                    final result = await context.push('/new-parte');
                    if (!mounted) return;

                    if (result == true) {
                      ref
                          .read(partesFechaProvider.notifier)
                          .fetchPartesPorFecha(
                            _fechaSeleccionada,
                            departamentoId,
                            force: true,
                          );
                    }
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: Text(
                    'Nuevo parte',
                    style: textTheme.bodyLarge?.copyWith(color: Colors.white),
                  ),
                ),
        );
      },
    );
  }

  String _nombreDia(String fechaISO) {
    final fecha = DateTime.parse(fechaISO);
    const dias = [
      'Domingo',
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
    ];
    return dias[fecha.weekday % 7];
  }
}
