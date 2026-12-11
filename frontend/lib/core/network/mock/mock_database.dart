/// "Banco" em memória da API mockada, em formato JSON.
/// POST e PUT alteram estas listas; o GET seguinte já vê a mudança.
/// Os textos são os mesmos que as telas do site mostram.
class MockDatabase {
  int _nextId = 100;

  /// Gera um id novo para recursos criados via POST.
  String newId(String prefix) => '$prefix${_nextId++}';

  /// Usuário logado na sessão mockada.
  final Map<String, dynamic> currentUser = {
    'name': 'Ana',
    'role': 'Dev Júnior',
    'team': 'Produto',
    'email': 'ana@nexus.example',
  };

  /// Opções de humor: id da API -> rótulo (a Home envia o rótulo).
  final Map<String, String> moods = {'otimo': 'Ótimo', 'bem': 'Bem', 'neutro': 'Neutro', 'dificil': 'Difícil'};

  List<String> get moodOptions => moods.values.toList();

  /// Humores registrados via POST /mood.
  final List<Map<String, dynamic>> moodLog = [];

  /// Card "Últimas notícias" da Home.
  final List<Map<String, dynamic>> homeNews = [
    {'title': 'Novo programa de mentoria', 'date': 'Hoje'},
    {'title': 'Atualização da política de home office', 'date': 'Ontem'},
    {'title': 'Boas-vindas aos novos colegas', 'date': 'Seg'},
  ];

  /// Card "Agenda da semana" da Home.
  final List<Map<String, dynamic>> agenda = [
    {'title': 'Integração de novos', 'when': 'Seg 9h'},
    {'title': '1:1 com gestor', 'when': 'Qua 14h'},
    {'title': 'Workshop de feedback', 'when': 'Sex 10h'},
  ];

  /// Textos fixos da página Mural corporativo (GET /news).
  final Map<String, dynamic> newsPage = {
    'title': 'Mural corporativo',
    'labels': {
      'featured': 'Destaque',
      'read': 'Ler notícia',
      'publish': '+ Publicar notícia (RH)',
      'opening': 'Abrindo notícia (exemplo)',
      'published': 'Notícia publicada',
      'empty': 'Nenhuma notícia nesta categoria',
    },
    'featured': {
      'id': 'n1',
      'category': 'comunicados',
      'title': 'Novo programa de mentoria',
      'summary': 'Inscrições abertas para mentores e mentorados.',
      'when': 'Hoje',
      'thumbnail': 'house',
    },
  };

  /// Feed do mural; POST /news insere no início.
  final List<Map<String, dynamic>> news = [
    {
      'id': 'n2',
      'category': 'comunicados',
      'title': 'Política de benefícios',
      'summary': 'Confira as novas orientações',
      'when': 'Ontem',
      'thumbnail': 'house',
    },
    {
      'id': 'n3',
      'category': 'comunicados',
      'title': 'Boas-vindas aos novos colegas',
      'summary': 'Conheça quem chegou aos times',
      'when': 'Segunda',
      'thumbnail': 'circle',
    },
    {
      'id': 'n4',
      'category': 'reconhecimentos',
      'title': 'Time Produto entregou no prazo',
      'summary': 'Parabéns a toda a equipe',
      'when': 'Sexta',
      'thumbnail': 'star',
    },
  ];

  /// Categorias em que o RH pode publicar.
  final List<String> publishableCategories = ['comunicados', 'eventos'];

  /// Próximos eventos do mural (GET /events).
  final Map<String, dynamic> events = {
    'title': 'Próximos eventos',
    'items': [
      {'id': 'ev1', 'date': '12/12', 'title': 'Café com a liderança', 'location': 'Sala principal'},
      {'id': 'ev2', 'date': '15/12', 'title': 'Treinamento de segurança', 'location': 'On-line'},
      {'id': 'ev3', 'date': '18/12', 'title': 'Confraternização', 'location': 'A confirmar'},
    ],
  };

  /// Aniversariantes do mural (GET /birthdays).
  final Map<String, dynamic> birthdays = {
    'title': 'Aniversariantes da empresa',
    'items': [
      {'name': 'Carla', 'detail': 'Hoje faz 10 anos'},
      {'name': 'Diego', 'detail': 'Faz 1 ano'},
    ],
  };

  /// Textos e dados da página Pesquisas e feedback (GET /surveys).
  final Map<String, dynamic> surveysPage = {
    'title': 'Pesquisas e feedback',
    'subtitle': 'Sua voz ajuda a melhorar a empresa',
    'labels': {
      'moodTitle': 'Como você está hoje?',
      'moodRecorded': 'Humor registrado',
      'moodAlreadyRecorded': 'Você já registrou seu humor hoje',
      'feedbackTitle': 'Sugestões e feedback',
      'subjectLabel': 'Assunto',
      'messageLabel': 'Sua mensagem',
      'anonymousLabel': 'Enviar como anônimo',
      'sendLabel': 'Enviar',
      'feedbackSent': 'Sugestão enviada',
      'openSurveysTitle': 'Pesquisas abertas',
      'openingSurvey': 'Abrindo pesquisa (exemplo)',
      'answerSentTitle': 'Resposta enviada',
      'answerSentMessage': 'Obrigado por participar da pesquisa.',
      'weeklyMoodTitle': 'Humor da semana (RH)',
    },
    'weeklyMood': [
      {'mood': 'otimo', 'percent': 35},
      {'mood': 'bem', 'percent': 40},
      {'mood': 'neutro', 'percent': 15},
      {'mood': 'dificil', 'percent': 10},
    ],
  };

  /// Pesquisas abertas; a "clima-mensal" é respondida pelo card de clima.
  final List<Map<String, dynamic>> surveys = [
    {
      'id': 'clima-mensal',
      'title': 'Clima mensal',
      'status': 'Até 12/12',
      'cardTitle': 'Pesquisa de clima',
      'question': 'Você recomendaria a empresa como lugar para trabalhar?',
      'legend': '1 = de jeito nenhum · 5 = com certeza',
      'scale': 5,
      'answerLabel': 'Responder',
      'answeredLabel': 'Respondida',
      'score': null,
    },
    {'id': 'humor-semanal', 'title': 'Humor semanal', 'status': 'Aberta'},
  ];

  /// Respostas recebidas via POST /surveys/{id}/answer.
  final List<Map<String, dynamic>> surveyAnswers = [];

  /// Pesquisa mostrada no card "Pesquisa de clima".
  final String climateSurveyId = 'clima-mensal';

  /// "Minhas sugestões" (GET /suggestions); POST insere no topo.
  final Map<String, dynamic> suggestionsPage = {
    'title': 'Minhas sugestões',
    'newStatus': 'Em análise',
  };

  final List<Map<String, dynamic>> suggestions = [
    {'id': 'sg1', 'subject': 'Sala de estudos', 'message': 'Uma sala silenciosa para estudar.', 'author': 'Ana', 'status': 'Em análise'},
    {'id': 'sg2', 'subject': 'Horário flexível', 'message': 'Entrada entre 8h e 10h.', 'author': 'Ana', 'status': 'Respondida'},
    {'id': 'sg3', 'subject': 'Mais mentorias', 'message': 'Abrir mais turmas de mentoria.', 'author': null, 'status': 'Aprovada'},
  ];

  /// Página Cultura e onboarding (GET /culture). A Home usa o "progress".
  final Map<String, dynamic> culture = {
    'title': 'Cultura e onboarding',
    'subtitle': 'Valores, políticas, guias e materiais de apoio',
    'documentMessage': 'Abrindo documento (exemplo)',
    'values': {
      'title': 'Nossos valores',
      'items': ['Colaboração', 'Transparência', 'Aprendizado', 'Respeito'],
    },
    'missionVision': {
      'title': 'Missão e visão',
      'items': [
        {'label': 'Missão', 'text': 'Desenvolver pessoas'},
        {'label': 'Visão', 'text': 'Crescer juntos'},
        {'label': 'Valores', 'text': 'Agir com ética e transparência'},
      ],
    },
    'policies': {
      'title': 'Políticas',
      'items': [
        {'id': 'conduta', 'title': 'Código de conduta', 'format': 'PDF'},
        {'id': 'governanca', 'title': 'Política de governança e de compliance', 'format': 'PDF'},
        {'id': 'assedio', 'title': 'Conscientização e combate ao assédio', 'format': 'PDF'},
      ],
    },
    'onboardingGuide': {
      'title': 'Guia de onboarding',
      'doneLabel': 'Feito',
      'pendingLabel': 'Pendente',
      'steps': [
        {'id': 'empresa', 'title': 'Conheça a empresa', 'done': true},
        {'id': 'acessos', 'title': 'Configure acessos', 'done': true},
        {'id': 'padrinho', 'title': 'Fale com seu padrinho', 'done': false},
      ],
    },
    'resources': {
      'title': 'Materiais de apoio',
      'items': [
        {'id': 'manual', 'title': 'Manual do colaborador', 'actionLabel': 'Abrir'},
        {'id': 'contatos', 'title': 'Contatos úteis', 'actionLabel': 'Abrir'},
        {'id': 'faq', 'title': 'Perguntas frequentes', 'actionLabel': 'Abrir'},
      ],
    },
    'firstDays': {
      'title': 'Primeiros 90 dias',
      'items': [
        {'label': 'Dia 1', 'description': 'Boas-vindas'},
        {'label': 'Dia 30', 'description': 'Primeira entrega'},
        {'label': 'Dia 90', 'description': 'Avaliação'},
      ],
    },
    'contacts': {
      'title': 'A quem recorrer',
      'items': [
        {'subject': 'Acessos e equipamentos', 'owner': 'TI'},
        {'subject': 'Benefícios e férias', 'owner': 'RH'},
        {'subject': 'Rotina do time', 'owner': 'Gestor'},
      ],
    },
    'progress': {
      'title': 'Progresso do onboarding',
      'label': 'Primeiros passos',
      'value': 0.6,
      'nextStep': 'Próximo: ler o código de conduta',
      'actionLabel': 'Continuar',
      'actionMessage': 'Próximo passo: ler o código de conduta',
    },
  };

  /// Página Hierarquia (GET /hierarchy): lista PLANA; a árvore é montada no site.
  final Map<String, dynamic> hierarchyPage = {
    'title': 'Hierarquia',
    'subtitle': 'Veja a estrutura da empresa e quem lidera cada time.',
    'labels': {
      'searchHint': 'Buscar pessoa ou cargo',
      'exportPdf': 'Exportar PDF',
      'exportMessage': 'Exportação em breve (exemplo)',
      'editStructure': 'Editar estrutura',
      'editMessage': 'Edição em breve (exemplo)',
      'peopleCard': 'Colaboradores',
      'positionsCard': 'Vagas abertas',
      'teamsCount': 'em {n} times',
      'treeTab': 'Árvore',
      'listTab': 'Lista',
      'expandAll': 'Expandir tudo',
      'collapseAll': 'Recolher tudo',
      'openPosition': 'Vaga aberta',
      'openPositionMessage': 'Vaga aberta (exemplo)',
      'showReports': 'Mostrar liderados',
      'hideReports': 'Esconder liderados',
      'noResults': 'Ninguém encontrado',
      'selectPerson': 'Selecione uma pessoa para ver os detalhes',
      'copyEmail': 'Copiar e-mail',
      'emailCopied': 'E-mail copiado',
      'close': 'Fechar',
    },
  };

  final List<Map<String, dynamic>> hierarchyPeople = [
    {'id': 'helena', 'name': 'Helena Rocha', 'role': 'CEO', 'department': 'diretoria', 'managerId': null, 'email': 'helena.rocha@nexus.com.br', 'photoUrl': null},
    {'id': 'carlos', 'name': 'Carlos Lima', 'role': 'Gerente de Produto', 'department': 'produto', 'managerId': 'helena', 'email': 'carlos.lima@nexus.com.br', 'photoUrl': null},
    {'id': 'patricia', 'name': 'Patrícia Ramos', 'role': 'Coordenadora de Produto', 'department': 'produto', 'managerId': 'carlos', 'email': 'patricia.ramos@nexus.com.br', 'photoUrl': null},
    {'id': 'ana', 'name': 'Ana Souza', 'role': 'Analista de Produto Pleno', 'department': 'produto', 'managerId': 'patricia', 'email': 'ana.souza@nexus.com.br', 'photoUrl': null},
    {'id': 'fernanda', 'name': 'Fernanda Gomes', 'role': 'Designer de UX Sênior', 'department': 'produto', 'managerId': 'patricia', 'email': 'fernanda.gomes@nexus.com.br', 'photoUrl': null},
    {'id': 'tiago', 'name': 'Tiago Martins', 'role': 'Analista de Produto Júnior', 'department': 'produto', 'managerId': 'patricia', 'email': 'tiago.martins@nexus.com.br', 'photoUrl': null},
    {'id': 'marina', 'name': 'Marina Alves', 'role': 'Gerente de Tecnologia', 'department': 'tecnologia', 'managerId': 'helena', 'email': 'marina.alves@nexus.com.br', 'photoUrl': null},
    {'id': 'victor', 'name': 'Victor Tavares', 'role': 'Coordenador de Tecnologia', 'department': 'tecnologia', 'managerId': 'marina', 'email': 'victor.tavares@nexus.com.br', 'photoUrl': null},
    {'id': 'larissa', 'name': 'Larissa Costa', 'role': 'Desenvolvedora Sênior', 'department': 'tecnologia', 'managerId': 'victor', 'email': 'larissa.costa@nexus.com.br', 'photoUrl': null},
    {'id': 'bruno', 'name': 'Bruno Martins', 'role': 'Desenvolvedor Pleno', 'department': 'tecnologia', 'managerId': 'victor', 'email': 'bruno.martins@nexus.com.br', 'photoUrl': null},
    {'id': 'diego', 'name': 'Diego Pires', 'role': 'Desenvolvedor Júnior', 'department': 'tecnologia', 'managerId': 'victor', 'email': 'diego.pires@nexus.com.br', 'photoUrl': null},
    {'id': 'camila', 'name': 'Camila Duarte', 'role': 'Coordenadora de QA', 'department': 'tecnologia', 'managerId': 'marina', 'email': 'camila.duarte@nexus.com.br', 'photoUrl': null},
    {'id': 'rafael', 'name': 'Rafael Nogueira', 'role': 'Analista de QA Pleno', 'department': 'tecnologia', 'managerId': 'camila', 'email': 'rafael.nogueira@nexus.com.br', 'photoUrl': null},
    {'id': 'paula', 'name': 'Paula Nunes', 'role': 'Gerente Comercial', 'department': 'comercial', 'managerId': 'helena', 'email': 'paula.nunes@nexus.com.br', 'photoUrl': null},
    {'id': 'sergio', 'name': 'Sérgio Barros', 'role': 'Coordenador de Vendas', 'department': 'comercial', 'managerId': 'paula', 'email': 'sergio.barros@nexus.com.br', 'photoUrl': null},
    {'id': 'eduardo', 'name': 'Eduardo Farias', 'role': 'Executivo de Contas Sênior', 'department': 'comercial', 'managerId': 'sergio', 'email': 'eduardo.farias@nexus.com.br', 'photoUrl': null},
    {'id': 'gabriela', 'name': 'Gabriela Silva', 'role': 'Executiva de Contas Pleno', 'department': 'comercial', 'managerId': 'sergio', 'email': 'gabriela.silva@nexus.com.br', 'photoUrl': null},
    {'id': 'lucas', 'name': 'Lucas Moreira', 'role': 'Executivo de Contas Júnior', 'department': 'comercial', 'managerId': 'sergio', 'email': 'lucas.moreira@nexus.com.br', 'photoUrl': null},
    {'id': 'rita', 'name': 'Rita Campos', 'role': 'Gerente de Pessoas e Cultura', 'department': 'pessoas-cultura', 'managerId': 'helena', 'email': 'rita.campos@nexus.com.br', 'photoUrl': null},
    {'id': 'marcos', 'name': 'Marcos Sá', 'role': 'Coordenador de T&D', 'department': 'pessoas-cultura', 'managerId': 'rita', 'email': 'marcos.sa@nexus.com.br', 'photoUrl': null},
    {'id': 'daniela', 'name': 'Daniela Pires', 'role': 'Analista de RH Pleno', 'department': 'pessoas-cultura', 'managerId': 'marcos', 'email': 'daniela.pires@nexus.com.br', 'photoUrl': null},
    {'id': 'isabela', 'name': 'Isabela Oliveira', 'role': 'Assistente de RH Júnior', 'department': 'pessoas-cultura', 'managerId': 'marcos', 'email': 'isabela.oliveira@nexus.com.br', 'photoUrl': null},
  ];

  final List<Map<String, dynamic>> openPositions = [
    {'id': 'vaga-ux', 'role': 'Designer de UX Júnior', 'department': 'produto', 'managerId': 'carlos'},
    {'id': 'vaga-dev', 'role': 'Desenvolvedor Júnior', 'department': 'tecnologia', 'managerId': 'marina'},
    {'id': 'vaga-qa', 'role': 'Analista de QA Júnior', 'department': 'tecnologia', 'managerId': 'marina'},
  ];

  /// Página Trilhas (GET /tracks): textos, dados do usuário, competências e prazos.
  final Map<String, dynamic> tracksPage = {
    'title': 'Trilhas de capacitação',
    'subtitle': 'Aprenda no seu ritmo e acompanhe sua evolução profissional.',
    'labels': {
      'searchHint': 'Buscar trilha',
      'inProgressCard': 'Trilhas em andamento',
      'availableCount': 'de {n} disponíveis',
      'completedCard': 'Concluídas',
      'noneCompleted': 'Nenhuma ainda',
      'hoursCard': 'Horas de estudo',
      'hoursValue': '{n} h',
      'hoursDetail': 'neste trimestre',
      'certificatesCard': 'Certificados',
      'certificatesDetail': 'emitido',
      'certificatesDetailPlural': 'emitidos',
      'continueEyebrow': 'Continue de onde parou',
      'continueDetail': 'Módulo {current} de {total} · {module} · {minutes} min restantes',
      'continueButton': 'Continuar trilha',
      'modulesCount': '{n} módulos',
      'progress': 'Progresso',
      'completed': 'Concluída',
      'start': 'Iniciar',
      'continue': 'Continuar',
      'certificate': 'Ver certificado',
      'certificateMessage': 'Abrindo certificado (exemplo)',
      'emptyFilter': 'Nenhuma trilha nesta categoria',
      'completedTitle': 'Trilha concluída',
      'completedMessage': 'Parabéns! Seu certificado foi emitido.',
      'evolutionTitle': 'Minha evolução',
      'evolutionText': 'Progresso geral nas trilhas de {year}.',
      'yearGoal': 'Meta do ano: {n}%',
      'competenciesTitle': 'Competências',
      'deadlinesTitle': 'Próximos prazos',
    },
    'year': 2026,
    'yearGoal': 80,
    'competencies': [
      {'name': 'Cultura', 'value': 70},
      {'name': 'Comunicação', 'value': 35},
      {'name': 'Liderança', 'value': 10},
      {'name': 'Dados', 'value': 0},
    ],
    'deadlines': [
      {'day': '12', 'month': 'DEZ', 'title': 'Quiz de Cultura e valores', 'detail': 'Obrigatória'},
      {'day': '19', 'month': 'DEZ', 'title': 'Módulo 3 de Comunicação', 'detail': 'Recomendada'},
      {'day': '30', 'month': 'DEZ', 'title': 'Segurança da informação', 'detail': 'Obrigatória até o fim do mês'},
    ],
  };

  /// Dados de estudo do usuário: mudam quando ele avança nas trilhas.
  final Map<String, dynamic> trackStats = {
    'studyMinutes': 14 * 60,
    // Progresso geral do ano (inclui o que já foi feito antes destas trilhas)
    'yearProgress': 41.0,
  };

  /// Trilhas; progress vai de 0 a 100 e cada módulo tem a duração em minutos.
  final List<Map<String, dynamic>> tracks = [
    {
      'id': 'onboarding',
      'title': 'Onboarding Nexus',
      'description': 'Conheça a empresa, os valores, as políticas e as ferramentas do dia a dia.',
      'kind': 'obrigatoria',
      'icon': 'book',
      'duration': '6 h',
      'level': 'Iniciante',
      'progress': 100,
      'modules': [
        {'title': 'Boas-vindas', 'minutes': 30},
        {'title': 'História da Nexus', 'minutes': 40},
        {'title': 'Missão, visão e valores', 'minutes': 45},
        {'title': 'Políticas internas', 'minutes': 50},
        {'title': 'Benefícios', 'minutes': 40},
        {'title': 'Ferramentas do dia a dia', 'minutes': 60},
        {'title': 'Segurança no trabalho', 'minutes': 45},
        {'title': 'Primeiros passos', 'minutes': 50},
      ],
    },
    {
      'id': 'cultura',
      'title': 'Cultura e valores',
      'description': 'Como os valores da Nexus aparecem nas decisões e na forma de trabalhar.',
      'kind': 'obrigatoria',
      'icon': 'heart',
      'duration': '3 h',
      'level': 'Iniciante',
      'progress': 60,
      'modules': [
        {'title': 'Nossa cultura', 'minutes': 35},
        {'title': 'Os valores na prática', 'minutes': 40},
        {'title': 'Decisões com base nos valores', 'minutes': 40},
        {'title': 'Valores no dia a dia', 'minutes': 25},
        {'title': 'Quiz de Cultura e valores', 'minutes': 40},
      ],
    },
    {
      'id': 'comunicacao',
      'title': 'Comunicação e feedback',
      'description': 'Dê e receba feedback com clareza e construa conversas difíceis.',
      'kind': 'recomendada',
      'icon': 'chat',
      'duration': '4 h 30',
      'level': 'Intermediário',
      'progress': 25,
      'modules': [
        {'title': 'Comunicação não violenta', 'minutes': 45},
        {'title': 'Escuta ativa', 'minutes': 45},
        {'title': 'Feedback no dia a dia', 'minutes': 45},
        {'title': 'Conversas difíceis', 'minutes': 45},
        {'title': 'Comunicação escrita', 'minutes': 45},
        {'title': 'Apresentações curtas', 'minutes': 45},
      ],
    },
    {
      'id': 'lideranca',
      'title': 'Liderança de times',
      'description': 'Gestão de pessoas, delegação e acompanhamento de desempenho.',
      'kind': 'carreira',
      'icon': 'people',
      'duration': '12 h',
      'level': 'Avançado',
      'progress': 0,
      'modules': [
        {'title': 'Papéis de liderança', 'minutes': 60},
        {'title': 'Montando o time', 'minutes': 75},
        {'title': 'Delegação', 'minutes': 75},
        {'title': 'Metas e prioridades', 'minutes': 75},
        {'title': 'Conversas de desempenho', 'minutes': 75},
        {'title': 'Feedback para o time', 'minutes': 75},
        {'title': 'Reuniões produtivas', 'minutes': 60},
        {'title': 'Conflitos', 'minutes': 75},
        {'title': 'Desenvolvimento do time', 'minutes': 75},
        {'title': 'Plano de liderança', 'minutes': 75},
      ],
    },
    {
      'id': 'seguranca',
      'title': 'Segurança da informação',
      'description': 'Boas práticas para proteger dados da empresa e dos clientes.',
      'kind': 'obrigatoria',
      'icon': 'shield',
      'duration': '2 h',
      'level': 'Iniciante',
      'progress': 0,
      'modules': [
        {'title': 'Por que proteger dados', 'minutes': 30},
        {'title': 'Senhas e acessos', 'minutes': 30},
        {'title': 'Golpes e phishing', 'minutes': 30},
        {'title': 'Dados de clientes', 'minutes': 30},
      ],
    },
  ];

  /// Página PDI (GET /career). Nome, e-mail, gestor, organograma e autores
  /// dos feedbacks vêm de [hierarchyPeople], pelo id; trilhas, de [tracks].
  final Map<String, dynamic> career = {
    'personId': 'ana',
    'labels': {
      'editProfile': 'Editar perfil',
      'editMessage': 'Edição em breve (exemplo)',
      'manager': 'Gestor',
      'since': 'Na empresa desde',
      'level': 'Nível',
      'careerPathTitle': 'Caminho de carreira',
      'careerTrack': 'Trilha de carreira: {track}',
      'nextLevelTitle': 'Para chegar a {role}',
      'orgTitle': 'Minha posição na organização',
      'you': 'Você',
      'orgSummary': 'Você reporta a {manager} e trabalha com mais {n} pessoas do time de {team}.',
      'orgSummaryOne': 'Você reporta a {manager} e trabalha com mais 1 pessoa do time de {team}.',
      'orgSummaryAlone': 'Você reporta a {manager}.',
      'pdiTitle': 'Plano de desenvolvimento (PDI)',
      'pdiCycle': 'Ciclo {year}',
      'deadline': 'Prazo: {date}',
      'statusLabel': 'Status',
      'save': 'Salvar',
      'pdiUpdated': 'PDI atualizado',
      'tracksTitle': 'Trilhas em andamento',
      'allTracks': 'Ver todas as trilhas →',
      'competenciesTitle': 'Competências',
      'feedbacksTitle': 'Feedbacks recebidos',
      'certificatesTitle': 'Certificados',
      'noTracks': 'Nenhuma trilha em andamento',
    },
    'profile': {
      'role': 'Analista de Produto',
      'team': 'Time de Produto',
      'status': 'Ativa',
      'since': 'set/2023',
      'level': 'Analista Pleno',
    },
    'careerTrack': 'Produto',
    'steps': [
      {'id': 'assistente', 'role': 'Assistente de Produto', 'period': '2023 – 2024', 'state': 'concluido'},
      {'id': 'analista', 'role': 'Analista de Produto', 'period': 'desde 2024', 'state': 'atual'},
      {'id': 'senior', 'role': 'Analista Sênior', 'period': 'previsão 2026', 'state': 'proximo'},
      {'id': 'coordenador', 'role': 'Coordenador de Produto', 'period': 'previsão 2028', 'state': 'futuro'},
    ],
    'requirements': [
      {'title': 'Concluir trilha Comunicação e feedback', 'value': 25},
      {'title': 'Concluir trilha Dados para decisão', 'value': 0},
      {'title': 'Liderar 1 projeto de ponta a ponta', 'value': 50},
      {'title': 'Mentoria com Carlos Lima (6 encontros)', 'value': 66},
    ],
    'pdiCycle': 2026,
    'pdi': [
      {'id': 'apresentacoes', 'title': 'Melhorar apresentações para stakeholders', 'deadline': 'mar/2026', 'note': 'com apoio do gestor', 'status': 'em-andamento'},
      {'id': 'sql', 'title': 'Aprender análise de dados com SQL', 'deadline': 'jun/2026', 'note': 'trilha Dados para decisão', 'status': 'nao-iniciada'},
      {'id': 'onboarding', 'title': 'Concluir onboarding e trilha de Cultura', 'deadline': 'dez/2025', 'note': null, 'status': 'concluida'},
    ],
    'competencies': [
      {'name': 'Cultura', 'value': 70},
      {'name': 'Comunicação', 'value': 35},
      {'name': 'Análise de dados', 'value': 20},
      {'name': 'Gestão de projetos', 'value': 45},
    ],
    'feedbacks': [
      {'authorId': 'carlos', 'text': 'Ótima condução da pesquisa com usuários. Continue compartilhando os aprendizados.'},
      {'authorId': 'fernanda', 'text': 'Parceria muito boa nas entregas de design.'},
    ],
    'certificates': [
      {'title': 'Onboarding Nexus', 'date': 'Concluído em out/2023'},
    ],
  };

  /// Pessoas de referência da Ana (card "A quem recorrer").
  final List<Map<String, dynamic>> contacts = [
    {'name': 'Carla', 'role': 'RH'},
    {'name': 'Bruno', 'role': 'Meu gestor'},
    {'name': 'Diego', 'role': 'Meu padrinho'},
  ];

  final List<Map<String, dynamic>> pending = [
    {'title': 'Pesquisa de clima', 'detail': 'Até sexta'},
    {'title': 'Política de home office', 'detail': 'Ler'},
    {'title': 'Módulo 3 da trilha', 'detail': '30 min'},
  ];

  /// Card "Aniversários e chegadas" da Home.
  final List<Map<String, dynamic>> homeBirthdays = [
    {'name': 'Diego', 'occasion': 'Aniversário'},
    {'name': 'Júlia', 'occasion': 'Nova no time'},
    {'name': 'Rafael', 'occasion': '1 ano de casa'},
  ];

  /// Procura um item pelo id; null se não existir.
  static Map<String, dynamic>? findById(List<Map<String, dynamic>> list, String id) {
    for (final item in list) {
      if (item['id'] == id) return item;
    }
    return null;
  }
}
