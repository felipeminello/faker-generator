/// The first names and family names generated names are drawn from.
///
/// The first names are among the most registered in Brazil across the
/// generations (IBGE's 2010 census, plus the names most given to babies in
/// the 2020s), compound ones included, and none is in both lists. The family
/// names are the most common Portuguese ones plus the Italian, German,
/// Japanese and Arab ones frequent in the country.
// The lists are kept compact, several entries a line, instead of the one
// entry a line the formatter would give them.
// dart format off
abstract final class BrazilianNames {
  static const male = [
    // Compound names, each counted as one first name.
    'Antônio Carlos', 'Carlos Alberto', 'Carlos Eduardo', 'Davi Lucca',
    'Enzo Gabriel', 'João Gabriel', 'João Guilherme', 'João Lucas',
    'João Miguel', 'João Paulo', 'João Pedro', 'João Vitor', 'José Carlos',
    'José Roberto', 'Luiz Carlos', 'Luiz Fernando', 'Luiz Gustavo',
    'Luís Felipe', 'Marco Antônio', 'Paulo Henrique', 'Pedro Henrique',
    'Pedro Lucas',
    // Simple names.
    'Ademir', 'Adilson', 'Adriano', 'Agnaldo', 'Aílton', 'Alberto', 'Alcides',
    'Aldo', 'Alex', 'Alexandre', 'Alfredo', 'Almir', 'Álvaro', 'Amauri',
    'Anderson', 'André', 'Ângelo', 'Aníbal', 'Anselmo', 'Antônio', 'Armando',
    'Arnaldo', 'Arthur', 'Artur', 'Augusto', 'Benedito', 'Benício',
    'Benjamin', 'Bento', 'Bernardo', 'Breno', 'Bruno', 'Caetano', 'Caio',
    'Carlos', 'Cauã', 'Célio', 'César', 'Cícero', 'Cláudio', 'Cristiano',
    'Cristóvão', 'Daniel', 'Danilo', 'Dário', 'Davi', 'Denis', 'Diego',
    'Dirceu', 'Domingos', 'Douglas', 'Edgar', 'Edivaldo', 'Edmilson', 'Edson',
    'Eduardo', 'Elias', 'Elton', 'Emanuel', 'Emerson', 'Enzo', 'Erick',
    'Ernesto', 'Estevão', 'Eugênio', 'Evandro', 'Everton', 'Ezequiel',
    'Fabiano', 'Fábio', 'Fabrício', 'Felipe', 'Félix', 'Fernando', 'Flávio',
    'Francisco', 'Gabriel', 'Gael', 'Geraldo', 'Gilberto', 'Gilmar', 'Gilson',
    'Giovani', 'Gonçalo', 'Guilherme', 'Gustavo', 'Haroldo', 'Heitor',
    'Hélio', 'Henrique', 'Hugo', 'Humberto', 'Iago', 'Igor', 'Inácio',
    'Isaac', 'Ismael', 'Ivan', 'Jaime', 'Jair', 'Jefferson', 'Jerônimo',
    'Joaquim', 'João', 'Joel', 'Jonas', 'Jonathan', 'Jorge', 'José', 'Josué',
    'Juan', 'Juliano', 'Júlio', 'Kaique', 'Kauê', 'Kléber', 'Lauro', 'Leandro',
    'Leonardo', 'Leonel', 'Lorenzo', 'Lourenço', 'Luan', 'Lucas', 'Luciano',
    'Lúcio', 'Luís', 'Luiz', 'Manoel', 'Manuel', 'Marcelo', 'Márcio',
    'Marcos', 'Mário', 'Mateus', 'Matheus', 'Maurício', 'Mauro', 'Miguel',
    'Milton', 'Moacir', 'Moisés', 'Murilo', 'Natan', 'Nathan', 'Nelson',
    'Nicolas', 'Nilton', 'Noah', 'Norberto', 'Odair', 'Olavo', 'Orlando',
    'Oscar', 'Osvaldo', 'Otávio', 'Pablo', 'Patrick', 'Paulo', 'Pedro',
    'Pietro', 'Plínio', 'Rafael', 'Raimundo', 'Ramon', 'Raul', 'Ravi',
    'Reginaldo', 'Reinaldo', 'Renan', 'Renato', 'Ricardo', 'Rivaldo',
    'Roberto', 'Robson', 'Rodolfo', 'Rodrigo', 'Rogério', 'Rômulo', 'Ronaldo',
    'Ruan', 'Rubens', 'Rui', 'Samuel', 'Sandro', 'Saulo', 'Sebastião',
    'Sérgio', 'Severino', 'Silas', 'Sílvio', 'Tadeu', 'Theo', 'Thiago',
    'Tiago', 'Tobias', 'Tomás', 'Ulisses', 'Vagner', 'Valdemar', 'Valdir',
    'Valério', 'Valter', 'Vanderlei', 'Vicente', 'Victor', 'Vinícius',
    'Vitor', 'Wagner', 'Wallace', 'Walter', 'Wanderley', 'Washington',
    'Wellington', 'Wesley', 'Willian', 'Wilson', 'Yuri',
  ];

  static const female = [
    // Compound names, each counted as one first name.
    'Ana Beatriz', 'Ana Carolina', 'Ana Clara', 'Ana Cláudia', 'Ana Cristina',
    'Ana Júlia', 'Ana Laura', 'Ana Lúcia', 'Ana Luiza', 'Ana Paula',
    'Ana Sophia', 'Ana Vitória', 'Maria Alice', 'Maria Aparecida',
    'Maria Cecília', 'Maria Clara', 'Maria das Graças', 'Maria de Fátima',
    'Maria de Lourdes', 'Maria Eduarda', 'Maria Fernanda', 'Maria Helena',
    'Maria José', 'Maria Júlia', 'Maria Laura', 'Maria Luiza', 'Maria Vitória',
    // Simple names.
    'Adélia', 'Adriana', 'Agatha', 'Alessandra', 'Alice', 'Alícia', 'Aline',
    'Amanda', 'Amélia', 'Ana', 'Andréia', 'Ângela', 'Antonella', 'Antônia',
    'Aparecida', 'Ariane', 'Aurora', 'Bárbara', 'Beatriz', 'Benedita',
    'Betânia', 'Bianca', 'Brenda', 'Bruna', 'Camila', 'Carla', 'Carolina',
    'Caroline', 'Catarina', 'Cecília', 'Celina', 'Célia', 'Cíntia', 'Clara',
    'Clarice', 'Cláudia', 'Cleide', 'Conceição', 'Cristiane', 'Cristina',
    'Daiane', 'Dalva', 'Dandara', 'Daniela', 'Débora', 'Denise', 'Diana',
    'Dora', 'Edna', 'Eduarda', 'Elaine', 'Eliane', 'Elisa', 'Elisângela',
    'Eloá', 'Elza', 'Emanuelly', 'Emília', 'Estela', 'Esther', 'Eva',
    'Fabiana', 'Fabíola', 'Fátima', 'Fernanda', 'Flávia', 'Flora',
    'Francisca', 'Gabriela', 'Gabrielly', 'Giovanna', 'Gisele', 'Glória',
    'Graziela', 'Helena', 'Hellen', 'Heloísa', 'Hilda', 'Iara', 'Inês',
    'Ingrid', 'Irene', 'Isabel', 'Isabella', 'Isadora', 'Isis', 'Ivete',
    'Ivone', 'Jane', 'Jaqueline', 'Jéssica', 'Joana', 'Joice', 'Jordana',
    'Josefa', 'Josiane', 'Júlia', 'Juliana', 'Jussara', 'Karina', 'Karla',
    'Kátia', 'Kelly', 'Lara', 'Larissa', 'Laura', 'Lavínia', 'Leila',
    'Letícia', 'Lídia', 'Lilian', 'Lívia', 'Liz', 'Lorena', 'Lourdes',
    'Luana', 'Lúcia', 'Luciana', 'Luíza', 'Luzia', 'Madalena', 'Maitê',
    'Manuela', 'Mara', 'Marcela', 'Márcia', 'Margarida', 'Maria', 'Mariana',
    'Marina', 'Marisa', 'Marlene', 'Marta', 'Matilde', 'Melissa', 'Mercedes',
    'Michele', 'Milena', 'Mirella', 'Miriam', 'Mônica', 'Nádia', 'Nair',
    'Natália', 'Neide', 'Nicole', 'Nilza', 'Nina', 'Noemi', 'Odete', 'Olga',
    'Olívia', 'Paloma', 'Pâmela', 'Patrícia', 'Paula', 'Pietra', 'Poliana',
    'Priscila', 'Raimunda', 'Raquel', 'Rafaela', 'Rayssa', 'Rebeca',
    'Regina', 'Renata', 'Rita', 'Roberta', 'Rosa', 'Rosana', 'Rosângela',
    'Sabrina', 'Samara', 'Sandra', 'Sarah', 'Selma', 'Sílvia', 'Silvana',
    'Simone', 'Sofia', 'Solange', 'Sônia', 'Sophia', 'Stella', 'Sueli',
    'Suzana', 'Tainá', 'Talita', 'Tamires', 'Tânia', 'Tatiana', 'Tatiane',
    'Tereza', 'Terezinha', 'Thaís', 'Úrsula', 'Valdirene', 'Valentina',
    'Valéria', 'Vânia', 'Vanessa', 'Vera', 'Verônica', 'Vilma', 'Vitória',
    'Viviane', 'Yara', 'Yasmin', 'Zilda', 'Zuleide',
  ];

  /// Family names as written without their particle.
  static const surnames = [
    // Portuguese.
    'Abreu', 'Aguiar', 'Albuquerque', 'Almeida', 'Alves', 'Amaral', 'Andrade',
    'Anjos', 'Antunes', 'Aragão', 'Arantes', 'Araújo', 'Arruda', 'Assis',
    'Assunção', 'Ávila', 'Azevedo', 'Bandeira', 'Barbosa', 'Barreto',
    'Barros', 'Bastos', 'Batista', 'Bento', 'Bezerra', 'Bittencourt',
    'Braga', 'Bragança', 'Brandão', 'Brito', 'Brum', 'Bueno', 'Cabral',
    'Caetano', 'Caldas', 'Caldeira', 'Camargo', 'Campelo', 'Campos',
    'Cardoso', 'Carmo', 'Carneiro', 'Carvalho', 'Castro', 'Cavalcanti',
    'Chaves', 'Coelho', 'Conceição', 'Cordeiro', 'Correia', 'Costa', 'Couto',
    'Coutinho', 'Cruz', 'Cunha', 'Damasceno', 'Dias', 'Diniz', 'Domingues',
    'Duarte', 'Espírito Santo', 'Esteves', 'Estrela', 'Fagundes', 'Falcão',
    'Faria', 'Farias', 'Feitosa', 'Fernandes', 'Ferreira', 'Figueira',
    'Figueiredo', 'Fonseca', 'Fontes', 'Fontoura', 'Franco', 'Freitas',
    'Frota', 'Galvão', 'Garcia', 'Godoy', 'Góis', 'Gomes', 'Gonçalves',
    'Goulart', 'Guerra', 'Guimarães', 'Henriques', 'Holanda', 'Honorato',
    'Jardim', 'Jesus', 'Jordão', 'Lacerda', 'Leal', 'Leão', 'Leite', 'Lemos',
    'Lessa', 'Lima', 'Lins', 'Lopes', 'Loureiro', 'Lourenço', 'Luz',
    'Macedo', 'Machado', 'Magalhães', 'Maia', 'Malta', 'Marinho', 'Marques',
    'Martins', 'Mascarenhas', 'Matos', 'Medeiros', 'Medina', 'Meireles',
    'Melo', 'Mendes', 'Mendonça', 'Menezes', 'Mesquita', 'Miranda',
    'Monteiro', 'Montenegro', 'Moraes', 'Moreira', 'Moreno', 'Mota', 'Moura',
    'Muniz', 'Nascimento', 'Neves', 'Nóbrega', 'Nogueira', 'Novaes', 'Nunes',
    'Oliveira',
    'Pacheco', 'Paiva', 'Passos', 'Paz', 'Peixoto', 'Pereira', 'Pimentel',
    'Pinheiro', 'Pinto', 'Pires', 'Pontes', 'Porto', 'Prado', 'Prazeres',
    'Quaresma', 'Queiroz', 'Ramalho', 'Ramos', 'Rangel', 'Rebouças', 'Reis',
    'Rezende', 'Ribas', 'Ribeiro', 'Rios', 'Rocha', 'Rodrigues', 'Rosa',
    'Salgado', 'Sales', 'Sampaio', 'Santana', 'Santos', 'Seixas', 'Sena',
    'Serra', 'Silva', 'Silveira', 'Simões', 'Siqueira', 'Soares', 'Sousa',
    'Souza', 'Tavares', 'Teixeira', 'Tenório', 'Toledo', 'Torres', 'Uchoa',
    'Valadares', 'Vale', 'Valente', 'Vargas', 'Vasconcelos', 'Vaz', 'Veloso',
    'Viana', 'Vidal', 'Vieira', 'Xavier',
    // Italian, German, Japanese and Arab, frequent in Brazil.
    'Becker', 'Bertoldi', 'Bianchi', 'Colombo', 'Ferrari', 'Haddad',
    'Hoffmann', 'Klein', 'Krüger', 'Lombardi', 'Moretti', 'Müller',
    'Nakamura', 'Nassar', 'Ricci', 'Romano', 'Rossi', 'Sato', 'Schmidt',
    'Schneider', 'Suzuki', 'Tanaka', 'Watanabe', 'Weber', 'Yamamoto',
    'Zanella',
  ];

  /// The particle a family name may be written with (`da Silva`,
  /// `dos Santos`).
  static const particles = {
    'Silva': 'da', 'Costa': 'da', 'Conceição': 'da', 'Cruz': 'da',
    'Rocha': 'da', 'Luz': 'da', 'Paz': 'da', 'Cunha': 'da', 'Fonseca': 'da',
    'Mota': 'da', 'Rosa': 'da', 'Silveira': 'da', 'Assunção': 'da',
    'Oliveira': 'de', 'Souza': 'de', 'Sousa': 'de', 'Jesus': 'de',
    'Assis': 'de', 'Lima': 'de', 'Almeida': 'de', 'Andrade': 'de',
    'Araújo': 'de', 'Carvalho': 'de', 'Moraes': 'de', 'Castro': 'de',
    'Freitas': 'de', 'Melo': 'de', 'Barros': 'de', 'Macedo': 'de',
    'Medeiros': 'de', 'Matos': 'de', 'Albuquerque': 'de', 'Abreu': 'de',
    'Azevedo': 'de', 'Brito': 'de', 'Campos': 'de', 'Nascimento': 'do',
    'Carmo': 'do', 'Prado': 'do', 'Amaral': 'do', 'Espírito Santo': 'do',
    'Vale': 'do', 'Couto': 'do', 'Santos': 'dos', 'Reis': 'dos',
    'Anjos': 'dos', 'Passos': 'dos', 'Ramos': 'dos', 'Prazeres': 'dos',
  };

  /// Family names that are never written without their particle (one is
  /// `Maria de Jesus`, never `Maria Jesus`).
  static const alwaysWithParticle = {
    'Anjos', 'Assunção', 'Carmo', 'Conceição', 'Espírito Santo', 'Jesus',
    'Luz', 'Paz', 'Prazeres',
  };

  /// What a man's name may end with, after the family names.
  static const maleSuffixes = ['Filho', 'Júnior', 'Neto'];
}
// dart format on
