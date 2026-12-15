# Impulso alpha.14 revisada — entrega por link, cópia de links e modo noturno

Atualização preparada sobre a **alpha.13 de links e mural que já foi instalada**. Não altera automaticamente o projeto real. Leia e confirme o procedimento antes de executá-lo.

## O que esta versão faz

- **Novo tipo: aluno entrega um link pelo grupo.** Ao criar a atividade, a professora escolhe esse tipo; um integrante do grupo registra a entrega colando um link HTTPS do trabalho, por exemplo um vídeo no YouTube. Para marcar como entregue, o link é obrigatório. A professora e os integrantes do grupo poderão abrir o link do trabalho no Impulso; outros grupos não recebem esse link pelo Impulso. O aluno pode deixar a atividade pendente sem link e alterá-lo depois. A professora deve conseguir acesso ao vídeo conforme as configurações do serviço externo; o Impulso não verifica se o vídeo existe ou se está acessível.
- O novo tipo é diferente do **local de entrega** que a professora informa: aqui o link é o próprio trabalho enviado pelo grupo. Ele é uma entrega por grupo e, por segurança das entregas já registradas, o tipo é escolhido na criação e não pode ser trocado depois; para um tipo diferente, crie outra atividade. As regras existentes de pontos e medalhas se aplicam quando o grupo marca a atividade como entregue; esse ato não comprova que o vídeo está acessível ou correto.

- Na criação ou edição de uma atividade, a professora pode selecionar outra atividade e clicar em **Copiar links**. A escolha copia o tipo de local de entrega e os links correspondentes, não nome, prazo, pontos, medalha, tarefa ou demais dados. A atividade de origem não muda. É preciso clicar em **Salvar** para concluir.
- Para o modo sala, é copiado o link da sala. Para o modo grupo, são copiados apenas links não vazios de grupos que existem e são pertinentes ao escopo selecionado na atividade de destino. Na atividade ligada a uma demanda, somente o grupo daquela demanda entra na cópia. Links de outros grupos e campos sem link na origem não substituem o que já está preenchido no destino. Grupos novos sem link precisam ser preenchidos manualmente.
- Se a cópia substituir um link preenchido ou mudar o tipo enquanto o tipo atual tem links preenchidos, pede confirmação. Cancelar deixa o formulário como estava. Ao escolher outro tipo, os campos do tipo anterior continuam armazenados como rascunho; somente os do tipo escolhido são usados para exibição. Revise os links antes de salvar, especialmente após trocar o escopo. A cópia não acompanha alterações futuras da atividade de origem.
- O botão **Escuro/Claro** muda o tema e salva a preferência da conta, inclusive quando ela entrar em outro dispositivo. Por padrão, a conta usa o tema claro. Se o serviço de tema não estiver disponível, o botão fica desativado. Se falhar ao salvar, a tela informa o erro e mantém o tema anterior.
- Como na alpha.13, a professora cria as pastas e configura quem tem acesso no Google Drive. O Impulso mostra apenas o link pertinente ao grupo, mas **não configura nem verifica as permissões da pasta** e não faz upload automático.

## Segurança antes de instalar

1. Confirme que o projeto é o mesmo da alpha.13 instalada e revise os arquivos. São dois SQLs novos: o primeiro cria a preferência privada de tema; o segundo acrescenta o tipo de atividade e reforça a validação do link enviado. Eles não apagam atividades anteriores nem alteram o mural. Ele verifica a presença de elementos da alpha.13 e impede uma segunda aplicação, mas essas verificações não provam a compatibilidade completa do banco real.
2. **Faça uma cópia atualizada** antes da alteração se houve dados novos desde o último backup. O backup anterior foi baixado, mas sua restauração não foi testada; ele não inclui arquivos do Storage. Verifique separadamente se há arquivos no Storage agora. Não compartilhe senhas ou arquivos de backup aqui.
3. Combine uma janela sem utilização. Faça a instalação **somente após confirmação específica**, observando o resultado de cada etapa. Não execute novamente os SQLs 008, 009 ou 011; não use a candidata antiga de Drive/arquivamento ou o SQL 010.

## Procedimento para depois da confirmação

1. No Supabase correto, abra SQL Editor e execute **uma vez, integralmente**, primeiro `database-updates/202611130012_alpha14_tema.sql`. Se tiver sucesso, execute **uma vez, integralmente**, `database-updates/202611130013_alpha14_entrega_por_link.sql`. São transações separadas: se o segundo falhar, o primeiro já terá sido aplicado. Se qualquer um der erro, pare e peça orientação; não reaplique e não tente restaurar por conta própria. Compartilhe apenas o texto do erro, sem informações pessoais ou credenciais.
2. No projeto do site já instalado, substitua `src/main.js` e `src/style.css` e adicione `src/delivery-link-copy.js`, mantendo os mesmos caminhos. Opcionalmente atualize `package.json` e `package-lock.json` do pacote se os usa para versionamento e testes. Preserve `src/config.js`, secrets e todos os outros arquivos; não há função Edge nova.
3. Publique pelo processo que já utiliza e recarregue o site. Não use o pacote como substituição integral da pasta: ele contém apenas a atualização incremental.
4. Com dados fictícios e contas de teste, copie o link de sala e depois links diferentes de dois grupos. Teste confirmação e cancelamento, uma atividade vinculada a uma demanda e um grupo novo sem link. Confirme que nome e outros dados não foram alterados e que cada aluno vê apenas o link apropriado. Confira também as permissões reais das pastas no Drive.
5. Crie uma atividade de entrega por link. Com um aluno, confirme que não é possível marcar como entregue sem link e envie um link fictício válido; confira como professora, no mesmo grupo e em outro grupo. Teste reabrir como pendente, editar o link e verificar pontos/medalhas conforme as regras da atividade. Não use vídeos pessoais para o teste.
6. Teste o modo escuro e claro com professora e aluno: altere em uma conta, entre na outra, recarregue e confira que cada escolha é independente. Verifique a leitura nas principais telas. Se algo não funcionar, suspenda o uso e peça orientação antes de tentar reversão.

## Testes e limites

Foram executados testes locais das funcionalidades anteriores, testes do SQL e da lógica de cópia, compilação do site e testes de navegador com Supabase simulado. Foram verificados entrega por link por grupo, obrigatoriedade do link, privacidade entre grupos, isolamento das preferências entre usuários simulados, persistência, perfis, bloqueio de senha inicial, permissão da tabela, proteção contra reaplicação, cópia por grupo/escopo e confirmação. **Esses testes não são uma validação no Supabase, no Google Drive ou no site reais.** O teste automatizado não cobre todas as combinações visuais ou de acessibilidade; revise as principais telas com as contas reais de teste após autorização.

Notícias por conta, arquivamento/restauração e demais pendências não fazem parte desta versão. A integração automática com Drive continua adiada. Não instale a candidata experimental anterior sobre a alpha.13/14.

**Pacote correto:** use o arquivo alpha.14 *revisada* com este guia e os dois SQLs. O ZIP alpha.14 anterior não contém a entrega por link; não misture arquivos dos dois pacotes.
