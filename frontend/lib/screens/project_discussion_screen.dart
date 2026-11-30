import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/project_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/social_post.dart';
import '../models/budget_proposal.dart';
import '../models/milestone_model.dart';
import '../models/proposal_milestone.dart';
import 'package:file_picker/file_picker.dart';
import '../widgets/chat_input.dart';
import '../widgets/breadcrumbs_widget.dart';
import '../models/change_request_model.dart';

class ProjectDiscussionScreen extends StatefulWidget {
  final Project project;
  const ProjectDiscussionScreen({super.key, required this.project});

  @override
  State<ProjectDiscussionScreen> createState() => _ProjectDiscussionScreenState();
}

class _ProjectDiscussionScreenState extends State<ProjectDiscussionScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _isSearching = false;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade900,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Buscar en chat...",
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : Text(widget.project.title),
        actions: [],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(34),
          child: BreadcrumbsWidget(
            currentPath: "/discusion/${widget.project.id}/${widget.project.title}",
            items: [
              BreadcrumbItem(title: 'Inicio', path: '/'),
              BreadcrumbItem(title: 'Obras', path: '/feed'),
              BreadcrumbItem(title: widget.project.title),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSmartContractHeader(context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: _MilestonesProgressWidget(projectId: widget.project.id!),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _ChatTab(project: widget.project, channel: "LOCAL", searchQuery: _searchQuery),
                _ChatTab(project: widget.project, channel: "PUBLIC", searchQuery: _searchQuery),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartContractHeader(BuildContext context) {
    final api = Provider.of<ApiService>(context, listen: false);
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    final isCompany = user?.isCompany ?? false;

    return FutureBuilder<List<Milestone>>(
      future: api.getMilestones(widget.project.id!),
      builder: (context, milestoneSnap) {
        final milestones = milestoneSnap.data ?? [];
        final currentIndex = widget.project.currentMilestoneIndex ?? 0;
        final currentMilestone = (currentIndex < milestones.length) ? milestones[currentIndex] : null;

        Color bgColor = Colors.blue.shade100;
        String text = "ESTADO: ${widget.project.status}";
        Widget? action;

        if (widget.project.status == 'IN_PROGRESS' && currentMilestone != null) {
          if (currentMilestone.status == 'IN_PROGRESS') {
            bgColor = Colors.orange.shade100;
            text = "HITO ACTUAL: ${currentMilestone.name}\n(EN EJECUCIÃ“N)";
            if (isCompany) {
              action = ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text("SUBIR EVIDENCIA & FINALIZAR HITO"),
                onPressed: () => _showEvidenceUploadDialog(context, currentMilestone.id),
              );
            }
          } else if (currentMilestone.status == 'VALIDATING') {
            bgColor = Colors.purple.shade100;
            text = "CERTIFICACIÃ“N VECINAL: ${currentMilestone.name}";
            if (!isCompany) {
              action = Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    icon: const Icon(Icons.thumb_up),
                    label: const Text("CONFORME"),
                    onPressed: () => _voteMilestone(context, currentMilestone.id, true),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                    icon: const Icon(Icons.thumb_down),
                    label: const Text("DUDAS"),
                    onPressed: () => _voteMilestone(context, currentMilestone.id, false),
                  ),
                ],
              );
            }
          }
        } else if (widget.project.status == 'PROPOSED') {
          bgColor = Colors.indigo.shade50;
          text = "PROPUESTA CIUDADANA - FASE DE CONSENSO Y LICITACION";
          if (isCompany) {
            action = ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade700, foregroundColor: Colors.black),
              icon: const Icon(Icons.gavel),
              label: const Text("PRESENTAR PROPUESTA TECNICA", style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => _showProposalDialog(context),
            );
          } else {
            action = Column(
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.how_to_vote, size: 22, color: Colors.white),
                  label: const Text("VOTAR Y APOYAR ESTA OBRA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  onPressed: () => _voteProjectSupport(context),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.indigo.shade900,
                    side: BorderSide(color: Colors.indigo.shade300),
                  ),
                  icon: const Icon(Icons.request_quote_outlined, size: 18),
                  label: const Text("VER OFERTAS DE EMPRESAS Y VOTAR LICITACION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  onPressed: () => _showProposalsListDialog(context),
                ),
              ],
            );
          }
        } else if (widget.project.status == 'COMPLETED') {
          bgColor = Colors.green.shade100;
          text = "OBRA COMPLETADA TOTALMENTE";
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: bgColor,
          child: Column(
            children: [
              Text(text, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 5),
              if (widget.project.status == 'PROPOSED') ...[
                Text(
                  "Quorum de Aprobacion Vecinal: ${(widget.project.approvalVotes + widget.project.sponsorsCount)} / ${(widget.project.targetVotes > 0 ? widget.project.targetVotes : 10)} firmas requeridas",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo.shade900),
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: widget.project.targetVotes > 0
                      ? ((widget.project.approvalVotes + widget.project.sponsorsCount) / widget.project.targetVotes).clamp(0.0, 1.0)
                      : 0.0,
                  backgroundColor: Colors.white.withValues(alpha: 0.5),
                  color: Colors.indigo.shade700,
                  minHeight: 6,
                ),
                const SizedBox(height: 6),
              ],
              if (widget.project.budgetRequired > 0) ...[
                _buildFundingSection(context),
                const SizedBox(height: 8),
              ],
              if (currentMilestone != null && currentMilestone.status == 'VALIDATING') ...[
                Text("Certificación Vecinal: ${currentMilestone.positiveVotes} Votos Positivos / ${currentMilestone.negativeVotes} Observaciones (Meta: ${widget.project.targetVotes > 0 ? widget.project.targetVotes : 10})", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: widget.project.targetVotes > 0 ? (currentMilestone.positiveVotes / widget.project.targetVotes).clamp(0, 1) : 0,
                  backgroundColor: Colors.white.withValues(alpha: 0.5),
                  color: Colors.green,
                ),
              ],
              if (action != null) ...[const SizedBox(height: 8), action]
            ],
          ),
        );
      },
    );
  }

  Widget _buildFundingSection(BuildContext context) {
    final p = widget.project;
    final collected = p.budgetCollected;
    final required = p.budgetRequired;
    final pct = required > 0 ? (collected / required).clamp(0.0, 1.0) : 0.0;
    final user = Provider.of<AuthService>(context, listen: false).currentUser;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("RecaudaciÃ³n: \$${collected.toStringAsFixed(0)} / \$${required.toStringAsFixed(0)}",
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            Text("${(pct * 100).toStringAsFixed(0)}%", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: pct,
          backgroundColor: Colors.white.withValues(alpha: 0.5),
          color: Colors.green,
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.volunteer_activism),
            label: const Text("PATROCINAR"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: user != null
                ? () => _showSponsorDialog(context)
                : () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Inicia sesiÃ³n para patrocinar"))),
          ),
        ),
      ],
    );
  }

  void _showSponsorDialog(BuildContext context) {
    final amountCtrl = TextEditingController();
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Patrocinar Obra"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Saldo disponible: \$${(user?.wallet ?? 0).toStringAsFixed(0)}",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: "Monto a aportar (\$)", prefixText: "\$"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCELAR")),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountCtrl.text) ?? 0.0;
              if (amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ingresa un monto vÃ¡lido")));
                return;
              }
              final api = Provider.of<ApiService>(context, listen: false);
              final msg = await api.sponsorProject(widget.project.id!, amount: amount);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            child: const Text("PATROCINAR"),
          ),
        ],
      ),
    );
  }

  void _showEvidenceUploadDialog(BuildContext context, int milestoneId) {
    String? evidencePath;
    String? evidenceName;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInnerState) => AlertDialog(
          title: const Text("Subir Evidencia de Hito"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Sube una foto o documento que acredite la finalizaciÃ³n de esta fase."),
                const SizedBox(height: 15),
                if (evidenceName != null)
                  ListTile(title: Text(evidenceName!), leading: const Icon(Icons.file_present))
                else
                  ElevatedButton.icon(
                    onPressed: () async {
                      FilePickerResult? result = await FilePicker.platform.pickFiles();
                      if (result != null) {
                        setInnerState(() {
                          evidenceName = result.files.single.name;
                          evidencePath = result.files.single.path;
                        });
                      }
                    },
                    icon: const Icon(Icons.attach_file),
                    label: const Text("SELECCIONAR ARCHIVO"),
                  )
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCELAR")),
            ElevatedButton(
              onPressed: () async {
                if (evidencePath == null) return;
                final api = Provider.of<ApiService>(context, listen: false);
                final url = await api.uploadFile(evidencePath!);
                if (url == null) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al subir archivo")));
                  }
                  return;
                }
                final msg = await api.markMilestoneComplete(milestoneId, url);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                }
              },
              child: const Text("FINALIZAR HITO"),
            )
          ],
        ),
      ),
    );
  }

  void _voteMilestone(BuildContext context, int milestoneId, bool positive) async {
    final msg = await Provider.of<ApiService>(context, listen: false).voteMilestoneValidation(milestoneId, positive);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _voteProjectSupport(BuildContext context) async {
    final api = Provider.of<ApiService>(context, listen: false);
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Debes iniciar sesion para votar.")),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registrando voto vecinal..."), duration: Duration(milliseconds: 600)),
    );

    final msg = await api.voteProject(widget.project.id!);
    if (mounted) {
      final isErr = msg.toLowerCase().contains("error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isErr ? Colors.red : Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      api.fetchProjects();
      setState(() {});
    }
  }

  void _showProposalsListDialog(BuildContext context) {
    final api = Provider.of<ApiService>(context, listen: false);
    final user = Provider.of<AuthService>(context, listen: false).currentUser;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.gavel, color: Colors.indigo),
            SizedBox(width: 8),
            Text("Ofertas de Licitacion", style: TextStyle(fontSize: 16)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: FutureBuilder<List<BudgetProposal>>(
            future: api.getProposalsByProject(widget.project.id!),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
              }
              final proposals = snap.data ?? [];
              if (proposals.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Aun no hay ofertas de empresas para esta obra. Las empresas registradas pueden presentar sus propuestas tecnicas e hitos en cualquier momento.",
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: proposals.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, i) {
                  final prop = proposals[i];
                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(prop.companyName ?? 'Empresa Licitante', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text("\$${prop.amount.toStringAsFixed(0)} ARS", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14)),
                            ],
                          ),
                          if (prop.description != null && prop.description!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(prop.description!, style: const TextStyle(fontSize: 12, color: Colors.black87)),
                          ],
                          const SizedBox(height: 6),
                          Text("Votos de vecinos recibidos: ${prop.votes}", style: TextStyle(fontSize: 12, color: Colors.indigo.shade800, fontWeight: FontWeight.bold)),
                          if (user != null && !user.isCompany) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text("VOTAR ESTA OFERTA"),
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  final res = await api.voteBudgetProposal(prop.id!);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
                                    api.fetchProjects();
                                    setState(() {});
                                  }
                                },
                              ),
                            )
                          ]
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CERRAR")),
        ],
      ),
    );
  }

  void _showProposalDialog(BuildContext context, {BudgetProposal? existing}) {
    final amountCtrl = TextEditingController(text: existing?.amount.toString());
    final descCtrl = TextEditingController(text: existing?.description);
    List<ProposalMilestone> milestones = existing != null ? List.from(existing.milestones) : [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInnerState) => AlertDialog(
          title: Text(existing == null ? "Presentar Propuesta por Hitos" : "Editar Propuesta"),
          content: SizedBox(
            width: 600,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountCtrl,
                    decoration: const InputDecoration(labelText: "Presupuesto Total Estimado (\$)", prefixText: "\$"),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: "DescripciÃ³n General"),
                    maxLines: 2,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  const Text("Desglose por Hitos/Fases", style: TextStyle(fontWeight: FontWeight.bold)),
                  ...milestones.map((m) => Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                            IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () => setInnerState(() => milestones.remove(m)))
                          ],
                        ),
                        Text("${m.description} - \$${m.amount} (${m.durationDays} dÃ­as)"),
                        if (m.attachmentUrl != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: InkWell(
                              onTap: () {},
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.attach_file, size: 14, color: Colors.green),
                                  SizedBox(width: 4),
                                  Text("Ver DocumentaciÃ³n", style: TextStyle(fontSize: 11, color: Colors.green, decoration: TextDecoration.underline)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  )),
                  TextButton.icon(
                    onPressed: () => _addMilestoneToProposal(context, (m) => setInnerState(() => milestones.add(m))),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text("AÃ±adir Fase/Hito"),
                  )
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCELAR")),
            ElevatedButton(
              onPressed: () async {
                final api = Provider.of<ApiService>(context, listen: false);
                final user = Provider.of<AuthService>(context, listen: false).currentUser;
                final proposal = BudgetProposal(
                  id: existing?.id,
                  projectId: widget.project.id!,
                  companyId: user?.id,
                  amount: double.tryParse(amountCtrl.text) ?? 0.0,
                  description: descCtrl.text,
                  votes: existing?.votes ?? 0,
                  totalCitizens: existing?.totalCitizens ?? 0,
                  milestones: milestones,
                );

                String msg;
                if (existing == null) {
                  msg = await api.submitProposal(proposal);
                } else {
                  msg = await api.updateProposal(proposal);
                }

                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                }
              },
              child: Text(existing == null ? "ENVIAR PROPUESTA INTEGRAL" : "GUARDAR CAMBIOS"),
            ),
          ],
        ),
      ),
    );
  }

  void _addMilestoneToProposal(BuildContext context, Function(ProposalMilestone) onAdd) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final daysCtrl = TextEditingController();
    String? attachmentPath;
    String? attachmentName;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInnerState) => AlertDialog(
          title: const Text("Detalle de Fase/Hito"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nombre de la Fase")),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "QuÃ© se harÃ¡")),
                Row(
                  children: [
                    Expanded(child: TextField(controller: costCtrl, decoration: const InputDecoration(labelText: "Costo (\$)", prefixText: "\$"), keyboardType: TextInputType.number)),
                    const SizedBox(width: 10),
                    Expanded(child: TextField(controller: daysCtrl, decoration: const InputDecoration(labelText: "DuraciÃ³n (dÃ­as)"), keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 10),
                if (attachmentName != null)
                  ListTile(
                    title: Text(attachmentName!),
                    leading: const Icon(Icons.file_present),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setInnerState(() {
                        attachmentName = null;
                        attachmentPath = null;
                      }),
                    ),
                  )
                else
                  TextButton.icon(
                    onPressed: () async {
                      FilePickerResult? result = await FilePicker.platform.pickFiles();
                      if (result != null) {
                        setInnerState(() {
                          attachmentName = result.files.single.name;
                          attachmentPath = result.files.single.path;
                        });
                      }
                    },
                    icon: const Icon(Icons.attach_file),
                    label: const Text("Adjuntar DocumentaciÃ³n TÃ©cnica"),
                  )
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCELAR")),
            ElevatedButton(
              onPressed: () async {
                String? finalUrl;
                if (attachmentPath != null) {
                  finalUrl = await Provider.of<ApiService>(context, listen: false).uploadFile(attachmentPath!);
                }
                onAdd(ProposalMilestone(
                  name: nameCtrl.text,
                  description: descCtrl.text,
                  amount: double.tryParse(costCtrl.text) ?? 0.0,
                  durationDays: int.tryParse(daysCtrl.text) ?? 0,
                  attachmentUrl: finalUrl,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text("AÃ‘ADIR"),
            )
          ],
        ),
      ),
    );
  }
}

class _ChatTab extends StatefulWidget {
  final Project project;
  final String channel;
  final String searchQuery;
  const _ChatTab({required this.project, required this.channel, required this.searchQuery});

  @override
  State<_ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<_ChatTab> {
  SocialPost? _replyingTo;
  final ScrollController _scrollCtrl = ScrollController();
  final Map<String?, GlobalKey> _postKeys = {};

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context);
    final user = Provider.of<AuthService>(context).currentUser;
    final isCompany = user?.isCompany ?? false;

    return Column(
      children: [
        Expanded(
          child: FutureBuilder<List<SocialPost>>(
            future: widget.searchQuery.isNotEmpty
                ? api.searchPosts(widget.project.id!, widget.searchQuery)
                : api.getPosts(widget.project.id!, widget.channel),
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snap.hasData || snap.data!.isEmpty) {
                return const Center(child: Text("No hay mensajes"));
              }

              return ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: snap.data!.length,
                itemBuilder: (ctx, i) {
                  final post = snap.data![i];
                  return Container(
                    key: _postKeys.putIfAbsent(post.id, () => GlobalKey()),
                    child: _buildChatBubble(snap.data!, post),
                  );
                },
              );
            },
          ),
        ),
        _buildInputArea(isCompany, api)
      ],
    );
  }

  Widget _buildChatBubble(List<SocialPost> posts, SocialPost post) {
    final isProposal = post.budgetProposalId != null;
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    final isMe = user?.id == post.authorId;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          _buildParentReference(posts, post),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isProposal ? Colors.amber.shade50 : (isMe ? Colors.indigo.shade50 : Colors.white),
              border: isProposal ? Border.all(color: Colors.amber, width: 2) : Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 16),
              ),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.milestoneId != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.only(bottom: 5),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(10)),
                    child: const Text("âœ” Hito Validado por Empresa", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      post.authorName,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.indigo.shade800),
                    ),
                  ),
                if (post.content.isNotEmpty) Text(post.content, style: const TextStyle(fontSize: 15)),
                if (post.mediaType == 'IMAGE' && post.imageUrls.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        post.imageUrls.first,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, _, __) => Container(height: 180, color: Colors.grey.shade300, child: const Icon(Icons.image_not_supported)),
                      ),
                    ),
                  ),
                if (post.mediaType == 'VIDEO') _buildVideoPreview(),
                if (post.mediaType == 'DOCUMENT' && post.documentUrl != null) _buildPdfCard(post.documentUrl!),
                if (post.mediaType == 'AUDIO') _buildAudioPlayer(),
                if (isProposal) ...[
                  if (post.documentUrl != null)
                    _buildPdfCard(post.documentUrl!),
                  const Divider(),
                  Text("Propuesta: \$${post.budgetAmount}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  _BudgetVoteWidget(
                    proposalId: post.budgetProposalId!,
                    onUpdate: (old) {
                      if (mounted) {
                        final screenState = context.findAncestorStateOfType<_ProjectDiscussionScreenState>();
                        screenState?._showProposalDialog(context, existing: old);
                      }
                    },
                  ),
                ],
                if (post.changeRequestId != null) ...[
                  const Divider(),
                  const Text("Propuesta de Cambio de Proyecto", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                  const SizedBox(height: 8),
                  _ChangeRequestVoteWidget(requestId: post.changeRequestId!),
                ]
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _replyingTo = post),
                icon: const Icon(Icons.reply, size: 14),
                label: const Text("Responder", style: TextStyle(fontSize: 11)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey.shade700,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
                child: Text(_formatTime(post.timestamp), style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildParentReference(List<SocialPost> posts, SocialPost post) {
    if (post.parentPostId == null) return const SizedBox.shrink();
    final idx = posts.indexWhere((p) => p.id == post.parentPostId);
    if (idx == -1) {
      return Container(
        margin: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
          border: Border(left: BorderSide(color: Colors.grey.shade400, width: 3)),
        ),
        child: const Text("Mensaje eliminado", style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
      );
    }
    final parent = posts[idx];
    return InkWell(
      onTap: () => _scrollToParent(parent.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border(left: BorderSide(color: Colors.indigo.shade300, width: 3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(parent.authorName,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo)),
            const SizedBox(height: 2),
            Text(
              parent.content.isNotEmpty ? parent.content : "(adjunto)",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  void _scrollToParent(String? parentId) {
    if (parentId == null) return;
    final key = _postKeys[parentId];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 300),
        alignment: 0.2,
      );
    }
  }

  String _formatTime(int ts) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    return "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
  }

  Widget _buildVideoPreview() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8)),
      child: const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 50)),
    );
  }

  Widget _buildAudioPlayer() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.indigo.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(30)),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.indigo,
            radius: 15,
            child: Icon(Icons.play_arrow, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 4, color: Colors.indigo.withValues(alpha: 0.3))),
          const SizedBox(width: 8),
          const Text("0:45", style: TextStyle(fontSize: 12))
        ],
      ),
    );
  }

  Widget _buildPdfCard(String url) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          const FaIcon(FontAwesomeIcons.filePdf, color: Colors.red, size: 30),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Documento Adjunto.pdf", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text("1.4 MB", style: TextStyle(color: Colors.grey, fontSize: 11))
              ],
            ),
          ),
          Icon(Icons.download_rounded, color: Colors.grey.shade600)
        ],
      ),
    );
  }

  Widget _buildInputArea(bool isCompany, ApiService api) {
    return FutureBuilder<List<Milestone>>(
      future: Provider.of<ApiService>(context, listen: false).getMilestones(widget.project.id!),
      builder: (ctx, snap) {
        final milestones = snap.data ?? [];
        return ChatInput(
          milestones: milestones,
          onSend: (message, {attachmentType, file, milestone}) async {
            if (message.isEmpty && attachmentType == 'TEXT') return;

            String? uploadedUrl;
            if (!kIsWeb && file != null) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Subiendo archivo...")));
              uploadedUrl = await api.uploadFile(file.path);
              if (uploadedUrl == null) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al subir archivo")));
                }
                return;
              }
              String host = kIsWeb ? "http://localhost:8081" : "http://10.0.2.2:8081";
              uploadedUrl = "$host$uploadedUrl";
            } else if (kIsWeb && file != null) {
              uploadedUrl = "http://localhost:8081/mock-web-upload";
            }

            await api.sendPost(
              widget.project.id!,
              message,
              widget.channel,
              videoUrl: attachmentType == 'VIDEO' ? uploadedUrl : null,
              imageUrls: (attachmentType == 'IMAGE' || attachmentType == 'GIF') && uploadedUrl != null ? [uploadedUrl] : [],
              documentUrl: attachmentType == 'DOCUMENT' ? uploadedUrl : null,
              audioUrl: attachmentType == 'AUDIO' ? uploadedUrl : null,
              mediaType: attachmentType,
              milestoneId: milestone?.id,
              parentPostId: _replyingTo?.id,
              latitude: milestone != null ? -34.6037 : null,
              longitude: milestone != null ? -58.3816 : null,
            );

            debugPrint("Post enviado con éxito desde ${widget.project.id}");
            debugPrint("Contenido del post: $message");
            if (mounted) {
              try {
                setState(() {
                  _replyingTo = null;
                });
                
                // Scroll hacia abajo para ver el nuevo mensaje
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted && context.mounted) {
                    final double maxScroll = _scrollCtrl.position.pixels + 
                                               MediaQuery.of(context).viewInsets.bottom;
                    _scrollCtrl.animateTo(maxScroll,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                });
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Error al actualizar chat: ${e.toString()}"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }
}

class _BudgetVoteWidget extends StatefulWidget {
  final int proposalId;
  final Function? onUpdate;
  const _BudgetVoteWidget({required this.proposalId, this.onUpdate});

  @override
  State<_BudgetVoteWidget> createState() => _BudgetVoteWidgetState();
}

class _BudgetVoteWidgetState extends State<_BudgetVoteWidget> {
  BudgetProposal? proposal;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Provider.of<ApiService>(context, listen: false).getProposalDetails(widget.proposalId);
    if (mounted) setState(() => proposal = p);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context).currentUser;
    if (proposal == null) return const LinearProgressIndicator();

    double pct = proposal!.percentage;
    if (pct > 1.0) pct = 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Votos: ${proposal!.votes} / ${proposal!.totalCitizens} (Req: 80%)"),
        LinearProgressIndicator(value: pct, backgroundColor: Colors.grey.shade300, color: pct >= 0.8 ? Colors.green : Colors.blue),
        const SizedBox(height: 10),
        if (proposal!.milestones.isNotEmpty) ...[
          const Text("Desglose de Fases:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo)),
          const SizedBox(height: 5),
          ...proposal!.milestones.map((m) => Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text("â€¢ ${m.name}: \$${m.amount}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    Text("${m.durationDays} dÃ­as", style: const TextStyle(fontSize: 11, color: Colors.grey))
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(m.description, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ),
                if (m.attachmentUrl != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: InkWell(
                      onTap: () {},
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.attach_file, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text("Ver DocumentaciÃ³n", style: TextStyle(fontSize: 11, color: Colors.green, decoration: TextDecoration.underline)),
                        ],
                      ),
                    ),
                  )
              ],
            ),
          )),
          const Divider(),
        ],
        if (user != null && user.id == proposal!.companyId && widget.onUpdate != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => widget.onUpdate!(proposal),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text("EDITAR", style: TextStyle(fontSize: 12)),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                  label: const Text("ELIMINAR", style: TextStyle(fontSize: 12, color: Colors.red)),
                ),
              ],
            ),
          ),
        if (user != null && !user.isCompany)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final msg = await Provider.of<ApiService>(context, listen: false).voteBudgetProposal(widget.proposalId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                  _load();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: const Text("VOTAR ESTA PROPUESTA"),
            ),
          )
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Eliminar Propuesta"),
        content: const Text("Â¿EstÃ¡s seguro de que deseas retirar esta propuesta? Esta acciÃ³n no se puede deshacer."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCELAR")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              final msg = await Provider.of<ApiService>(context, listen: false).deleteProposal(widget.proposalId);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
              }
            },
            child: const Text("ELIMINAR"),
          )
        ],
      ),
    );
  }
}

class _MilestonesProgressWidget extends StatefulWidget {
  final int projectId;
  const _MilestonesProgressWidget({required this.projectId});
  @override
  State<_MilestonesProgressWidget> createState() => _MilestonesProgressWidgetState();
}

class _MilestonesProgressWidgetState extends State<_MilestonesProgressWidget> {
  List<Milestone> milestones = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await Provider.of<ApiService>(context, listen: false).getMilestones(widget.projectId);
    if (mounted) setState(() { milestones = res; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    if (loading) return const SizedBox(height: 20, child: LinearProgressIndicator());
    if (milestones.isEmpty) {
      if (user != null && user.isCompany) {
        return TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add_task),
          label: const Text("Definir Hitos del Proyecto"),
        );
      }
      return const SizedBox.shrink();
    }

    int totalPct = milestones.where((m) => m.status == 'COMPLETED' || m.status == 'VALIDATED').map((m) => m.percentage).fold(0, (a, b) => a + b);
    if (totalPct > 100) totalPct = 100;

    double totalEscrow = milestones.map((m) => m.amount ?? 0).fold(0, (a, b) => a + b);
    double paidEscrow = milestones.where((m) => m.status == 'COMPLETED' || m.status == 'VALIDATED').map((m) => m.amount ?? 0).fold(0, (a, b) => a + b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Hitos y Progreso", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            if (user != null && user.isCompany)
              TextButton.icon(
                onPressed: () => _showChangeRequestDialog(context),
                icon: const Icon(Icons.edit_calendar, size: 16, color: Colors.deepOrange),
                label: const Text("SOLICITAR CAMBIO", style: TextStyle(fontSize: 10, color: Colors.deepOrange)),
              ),
            Text("$totalPct%", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))
          ],
        ),
        if (totalEscrow > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text("ðŸ”’ Escrow: Pagado \$${paidEscrow.toStringAsFixed(0)} / Reservado \$${totalEscrow.toStringAsFixed(0)}",
                style: const TextStyle(fontSize: 11, color: Colors.indigo, fontWeight: FontWeight.bold)),
          ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: totalPct / 100.0,
          backgroundColor: Colors.grey.shade300,
          color: Colors.green,
          minHeight: 8,
        ),
        const SizedBox(height: 5),
        Wrap(
          spacing: 8,
          children: milestones.map((m) {
            final completed = m.status == 'COMPLETED' || m.status == 'VALIDATED';
            final current = m.status == 'IN_PROGRESS' || m.status == 'VALIDATING';

            Color color = Colors.grey.shade200;
            if (completed) color = Colors.green;
            if (current) color = Colors.orange;

            return Chip(
              label: Text(m.name, style: TextStyle(fontSize: 10, color: (completed || current) ? Colors.white : Colors.black87)),
              backgroundColor: color,
              padding: EdgeInsets.zero,
            );
          }).toList(),
        )
      ],
    );
  }

  void _showChangeRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _ChangeRequestDialog(projectId: widget.projectId),
    );
  }
}

class _ChangeRequestVoteWidget extends StatefulWidget {
  final int requestId;
  const _ChangeRequestVoteWidget({required this.requestId});
  @override
  State<_ChangeRequestVoteWidget> createState() => _ChangeRequestVoteWidgetState();
}

class _ChangeRequestVoteWidgetState extends State<_ChangeRequestVoteWidget> {
  bool voted = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: voted ? null : () async {
              await Provider.of<ApiService>(context, listen: false).voteChangeRequest(widget.requestId, true);
              setState(() => voted = true);
            },
            icon: const Icon(Icons.check, size: 16),
            label: const Text("APROBAR", style: TextStyle(fontSize: 11)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: voted ? null : () async {
              await Provider.of<ApiService>(context, listen: false).voteChangeRequest(widget.requestId, false);
              setState(() => voted = true);
            },
            icon: const Icon(Icons.close, size: 16),
            label: const Text("RECHAZAR", style: TextStyle(fontSize: 11)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          ),
        )
      ],
    );
  }
}

class _ChangeRequestDialog extends StatefulWidget {
  final int projectId;
  const _ChangeRequestDialog({required this.projectId});
  @override
  State<_ChangeRequestDialog> createState() => _ChangeRequestDialogState();
}

class _ChangeRequestDialogState extends State<_ChangeRequestDialog> {
  final reasonCtrl = TextEditingController();
  final budgetCtrl = TextEditingController();
  final dateCtrl = TextEditingController();
  String type = "BUDGET";

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Solicitar Cambio en Proyecto"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              items: const [
                DropdownMenuItem(value: "BUDGET", child: Text("SÃ³lo Presupuesto")),
                DropdownMenuItem(value: "TIMELINE", child: Text("SÃ³lo Fecha")),
                DropdownMenuItem(value: "BOTH", child: Text("Ambos")),
              ],
              onChanged: (v) => setState(() => type = v!),
              decoration: const InputDecoration(labelText: "Tipo de Cambio"),
            ),
            if (type != "TIMELINE")
              TextField(controller: budgetCtrl, decoration: const InputDecoration(labelText: "Nuevo Presupuesto Total", prefixText: "\$")),
            if (type != "BUDGET")
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: "Nueva Fecha Estimada (YYYY-MM-DD)")),
            TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: "Motivo del Cambio"), maxLines: 3),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR")),
        ElevatedButton(
          onPressed: () async {
            final req = ProjectChangeRequest(
              projectId: widget.projectId,
              type: type,
              proposedBudget: double.tryParse(budgetCtrl.text),
              proposedDate: dateCtrl.text.isEmpty ? null : dateCtrl.text,
              reason: reasonCtrl.text,
              originalBudget: 0,
              originalDate: DateTime.now().toString(),
            );
            await Provider.of<ApiService>(context, listen: false).submitChangeRequest(req);
            if (mounted) Navigator.pop(context);
          },
          child: const Text("ENVIAR SOLICITUD"),
        )
      ],
    );
  }
}