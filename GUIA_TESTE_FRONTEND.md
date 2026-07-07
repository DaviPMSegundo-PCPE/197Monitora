# 🧪 Guia de Teste - Frontend 197 Monitora

## ✅ Checklist de Verificação

### 1. **Estrutura e Assets**

- [ ] **Favicon**: Aba do navegador mostra o ícone
  - Localização: `/infra/img/favicon.ico`
  - Referência: `<link rel="icon" type="image/x-icon" href="/infra/img/favicon.ico">`

- [ ] **Logo**: Aparece no canto superior esquerdo
  - Localização: `/infra/img/logo_197_Moniotora.png`
  - Altura: 45px
  - Sempre visível

- [ ] **Arquivo CSS Global**: Estilos importados
  - Localização: `/frontend/src/styles/globals.css`
  - Importado em: `src/main.js`

### 2. **Header (Navegação)**

#### Desktop (1024px+)
- [ ] Logo visível no canto superior esquerdo
- [ ] Texto "197 Monitora" em dourado ao lado do logo
- [ ] Menu horizontal com 3 itens: Dashboard, Usuários, Configurações
- [ ] Links com highlight dourado ao hover
- [ ] Link ativo com underline dourado
- [ ] Borda inferior 3px em dourado
- [ ] Menu hamburger **NÃO** visível

#### Tablet (768px-1024px)
- [ ] Logo visível mas reduzido
- [ ] Texto do logo pode não aparecer
- [ ] Menu hamburger aparece
- [ ] Navegação responde ao click

#### Mobile (320px-768px)
- [ ] Logo 100% visível
- [ ] Ícone hamburger em dourado
- [ ] Menu sanduíche funciona ao clicar
- [ ] Links no menu com separação visual
- [ ] Menu fecha ao clicar em um link
- [ ] Sem espaço em branco excessivo

### 3. **Cores Globais**

- [ ] **Preto (#1a1a1a)**: Header e Footer
- [ ] **Cinza Claro (#f3f4f6)**: Fundo da página
- [ ] **Branco (#ffffff)**: Cards e conteúdo
- [ ] **Dourado (#d4af37)**: Bordas, detalhes, hover
- [ ] **Cinza Escuro (#404040)**: Textos principais
- [ ] **Cinza Médio (#6b7280)**: Textos secundários

### 4. **Dashboard**

- [ ] Título principal com subtítulo em cinza
- [ ] Borda inferior dourada sob o título
- [ ] 3 cards de estatísticas com:
  - [ ] Ícone emoji à esquerda
  - [ ] Título em uppercase pequeno
  - [ ] Número grande e bold
  - [ ] Sombra leve
  - [ ] Hover efeito de elevação
  - [ ] Card de API com cores dinâmicas (verde/vermelho)

- [ ] Seção "Usuários Recentes" com:
  - [ ] Grid responsivo (2-3 colunas em desktop, 1 em mobile)
  - [ ] Até 6 usuários mostrados
  - [ ] Botão "Ver Todos" se houver mais usuários
  - [ ] Cada card com header, body e footer

- [ ] Estados visuais:
  - [ ] Spinner durante carregamento
  - [ ] Mensagem de erro em fundo vermelho
  - [ ] Mensagem se sem dadoss

### 5. **Página de Usuários**

- [ ] Título com subtítulo
- [ ] Borda inferior dourada
- [ ] Lista de usuários com:
  - [ ] Avatar circular com gradiente dourado
  - [ ] Primeira letra do nome dentro do avatar
  - [ ] Nome do usuário em destaque
  - [ ] Meta informações: ID Telegram, Telefone
  - [ ] Data de criação
  - [ ] Badge de status (Ativo/Inativo)
  - [ ] Botão "Detalhes"

#### Responsividade
- [ ] **Desktop**: Grid com avatar, info, status e botão em linha
- [ ] **Tablet**: Layout ajustado com menos espaço
- [ ] **Mobile**: Avatar e info em coluna, status e botão em linha separada

- [ ] Estados:
  - [ ] Spinner durante carregamento
  - [ ] Mensagem se sem usuários
  - [ ] Erro com ícone de aviso

### 6. **Detalhes do Usuário**

- [ ] Botão "Voltar" funciona
- [ ] Header com:
  - [ ] Avatar grande (80px) com gradiente
  - [ ] Nome do usuário em h1
  - [ ] Badge de status
  
- [ ] Seção "Informações do Usuário":
  - [ ] 6 campos informativos
  - [ ] Labels em dourado e uppercase
  - [ ] Valores em preto

- [ ] Seção "Localização Atual":
  - [ ] Se tiver localização:
    - [ ] Latitude e longitude
    - [ ] Precisão em metros
    - [ ] Data/hora da última atualização
    - [ ] Botão "Ver no Google Maps"
  - [ ] Se não tiver: mensagem "Nenhuma localização"

- [ ] Seção "Histórico de Localizações":
  - [ ] Tabela com até 20 registros
  - [ ] Colunas: Data/Hora, Latitude, Longitude, Precisão
  - [ ] Scroll horizontal em mobile
  - [ ] Linhas alternadas (hover efeito)

### 7. **Configurações**

- [ ] Banner título com subtítulo
- [ ] 3 Cards de Status:
  - [ ] API Backend (verde se ok, vermelho se erro)
  - [ ] Banco de Dados (sempre azul/dourado)
  - [ ] Frontend (sempre azul/dourado)

- [ ] Seção "Configuração do Banco de Dados":
  - [ ] Tipo, Host, Porta em cards
  - [ ] Labels coloridos
  - [ ] Hover efeito

- [ ] Seção "Informações do Sistema":
  - [ ] Tabela com Navegador, SO, Data/Hora
  - [ ] Labels em dourado
  - [ ] Linhas alternadas com hover

- [ ] Seção "Documentação e Recursos":
  - [ ] 3 Links em cards com gradiente dourado
  - [ ] Ícones emoji
  - [ ] Hover efeito de elevação

### 8. **Footer**

- [ ] Texto com copyright
- [ ] Subtexto em dourado: "Desenvolvido com responsabilidade e segurança"
- [ ] Fundo preto
- [ ] Borda superior 3px em dourado
- [ ] Fica no final da página
- [ ] Responsivo em todos os tamanhos

### 9. **Responsividade Geral**

#### Desktop (1920px)
- [ ] Dois layouts lado a lado
- [ ] Espaçamento confortável
- [ ] Menus horizontais
- [ ] Tabelas expandidas

#### Tablet (768px)
- [ ] Layout único
- [ ] Ajuste de padding
- [ ] Menus adaptados
- [ ] Conteúdo centrado

#### Mobile (375px)
- [ ] Sem horizontal scroll
- [ ] Touch targets de 44px+
- [ ] Fontes legíveis (14px+)
- [ ] Menus hamburger
- [ ] Tabelas com scroll horizontal
- [ ] Sem espaços em branco grandes

### 10. **Interatividade**

- [ ] **Hover Effects**:
  - [ ] Cards elevam 4px
  - [ ] Links mudam cor para dourado light
  - [ ] Botões mudam cor com transição
  - [ ] Linhas de tabela mudam background

- [ ] **Navigation**:
  - [ ] Links de navegação funcionam
  - [ ] Volta para usuários é suave
  - [ ] Routes carregam corretamente
  - [ ] Página ativa está destacada

- [ ] **States**:
  - [ ] Loading com spinner (1s)
  - [ ] Error com mensagem vermelha
  - [ ] Empty com mensagem cinza
  - [ ] Badges com cores corretas

### 11. **Acessibilidade**

- [ ] **Contraste**: Textos legíveis em todos os backgrounds
- [ ] **Keyboard Navigation**: Tab navega pelos elementos
- [ ] **Focus Visible**: Elementos com focus têm border dourada
- [ ] **Links**: Identificáveis como clicáveis
- [ ] **Formulários**: Inputs com labels claras
- [ ] **Imagens**: Logo é semanticamente importante

### 12. **Performance**

- [ ] Página carrega em menos de 3 segundos
- [ ] Sem console errors críticos
- [ ] Sem layout shifts
- [ ] Animações suaves (60fps se possível)
- [ ] Imagens otimizadas (favicon, logo)

### 13. **Cross-Browser**

- [ ] **Chrome**: Layout correto, cores vivas
- [ ] **Firefox**: Layout correto, scrollbar customizado
- [ ] **Safari**: Layout correto, sem erros CSS
- [ ] **Edge**: Layout correto
- [ ] **Mobile Safari (iOS)**: Zoom desabilitado em inputs
- [ ] **Chrome Mobile**: Menu responsivo funciona

### 14. **Detalhes de Design**

- [ ] Nenhuma cor brilhante demais
- [ ] Design equilibrado sem excesso
- [ ] Dourado usado em lugares estratégicos
- [ ] Espaçamento consistente
- [ ] Tipografia hierárquica clara
- [ ] Sombras sutis (não forçadas)

---

## 🐛 Problemas Conhecidos a Verificar

1. **Fonte não carrega?**
   - Verificar se está usando system fonts (fallback)

2. **Favicon não aparece?**
   - Hard refresh (Ctrl+Shift+R)
   - Verificar se arquivo existe em `/infra/img/`

3. **Menu hamburger não funciona?**
   - Console deve estar sem erros
   - Verificar breakpoint em 768px

4. **Cores diferentes esperadas?**
   - Verificar CSS variables em globals.css
   - Limpar cache do navegador

5. **Layout quebrado em mobile?**
   - Verificar viewport meta tag em index.html
   - Zoom é 1.0, sem lock

---

## 📸 Screenshots Esperados

### Desktop
```
┌─────────────────────────────────────────────┐
│ Logo  197 Monitora    Dashboard | Usu. | Conf│
├─────────────────────────────────────────────┤
│ Dashboard                                     │
│                                              │
│ [Card] [Card] [Card]                        │
│                                              │
│ [User] [User] [User]                        │
│ [User] [User] [User]                        │
│                                              │
├─────────────────────────────────────────────┤
│ © 2026 197 Monitora - Desenvolvido com...  │
└─────────────────────────────────────────────┘
```

### Mobile
```
┌──────────────────────────┐
│ Logo  197M      ☰        │
├──────────────────────────┤
│ Dashboard                │
│                          │
│ [Card]                  │
│ [Card]                  │
│ [Card]                  │
│                          │
│ [User Card]             │
│ [User Card]             │
│                          │
├──────────────────────────┤
│ © 2026 197 Monitora     │
└──────────────────────────┘
```

---

## ✨ Critérios de Sucesso

- ✅ Todas as cores corretas
- ✅ Favicon visível
- ✅ Logo permanente e visível
- ✅ Responsivo em 5+ tamanhos diferentes
- ✅ Sem horizontal scroll
- ✅ Animações suaves
- ✅ Sem erros no console
- ✅ Acessível com keyboard
- ✅ Touch friendly em mobile
- ✅ Design profissional e elegante

---

**Última atualização**: 10 de Abril de 2026
