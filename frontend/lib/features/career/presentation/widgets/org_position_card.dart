import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/compact_person_card.dart';
import '../../domain/org_position_data.dart';
import 'card_title.dart';

/// Cartão "Minha posição na organização": mini organograma (superiores em
/// coluna e, ligados ao gestor, a pessoa e os colegas lado a lado) e o
/// resumo. Rola na horizontal quando não cabe.
class OrgPositionCard extends StatelessWidget {
  const OrgPositionCard({
    super.key,
    required this.title,
    required this.org,
    required this.youLabel,
    required this.summary,
    required this.onPersonTap,
  });

  final String title;
  final OrgPositionData org;

  /// Prefixo do cargo de quem está logado (ex.: "Você").
  final String youLabel;
  final String summary;
  final ValueChanged<CareerPerson> onPersonTap;

  static const _cardWidth = 190.0;
  static const _gap = AppSpacing.md;
  static const _connector = AppSpacing.md;
  static const _line = 2.0;
  static const _lineColor = AppColors.border;

  Widget _person(CareerPerson person, {bool me = false}) => SizedBox(
        width: _cardWidth,
        child: CompactPersonCard(
          name: person.name,
          role: me ? '$youLabel · ${person.role}' : person.role,
          initials: person.initials,
          photoUrl: person.photoUrl,
          avatarBackground: person.department.background,
          avatarForeground: person.department.foreground,
          highlighted: me,
          onTap: () => onPersonTap(person),
        ),
      );

  Widget get _vLine => Container(width: _line, height: _connector, color: _lineColor);

  @override
  Widget build(BuildContext context) {
    // A pessoa primeiro, depois os colegas
    final team = [org.me, ...org.peers];
    final rowWidth = team.length * _cardWidth + (team.length - 1) * _gap;

    final chart = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final boss in org.chain) ...[_person(boss), _vLine],
        // Linha horizontal ligando o gestor a cada pessoa do time
        SizedBox(
          width: rowWidth,
          child: Stack(
            children: [
              if (team.length > 1)
                Positioned(
                  top: 0,
                  left: _cardWidth / 2,
                  right: _cardWidth / 2,
                  child: Container(height: _line, color: _lineColor),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _gap,
                children: [
                  for (final p in team) Column(children: [_vLine, _person(p, me: p.id == org.me.id)]),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(title: title),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Center(child: chart),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(summary, style: AppTextStyles.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
