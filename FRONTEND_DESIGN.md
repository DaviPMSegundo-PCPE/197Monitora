# 🎨 Frontend - Design Profissional e Responsivo

## Visão Geral

O frontend foi completamente reformulado com um design profissional e responsivo, utilizando um esquema de cores elegante: **preto, branco, cinza e dourado**.

## 🎯 Características Principais

### Esquema de Cores
- **Preto (#1a1a1a)**: Fundo do cabeçalho e navegação
- **Cinza (#f3f4f6, #e5e7eb, #6b7280)**: Fundo da página, elementos secundários e textos
- **Dourado (#d4af37)**: Detalhes, bordas de páginas e elementos de destaque
- **Branco (#ffffff)**: Cartões e conteúdo principal

### Design Responsivo
- ✅ **Desktop** (1024px+): Layout completo com grid avançado
- ✅ **Tablet** (768px-1024px): Layout adaptado com ajustes de espaçamento
- ✅ **Mobile** (320px-768px): Layout única coluna, touch-friendly, sem excesso de detalhes

### Componentes Principais

#### 1. **Header (Cabeçalho Fixo)**
- Logo do projeto no canto superior esquerdo
- Navegação responsiva com menu hamburger em mobile
- Borda inferior em dourado
- Links com hover destacado

#### 2. **Dashboard**
- Cards de estatísticas com design elegante
- Grid responsivo de usuários recentes
- Animações suaves e transições
- Estados de carregamento e erros bem definidos

#### 3. **Página de Usuários**
- Lista com avatares customizados
- Badges de status (Ativo/Inativo)
- Grid responsivo
- Busca otimizada para mobile

#### 4. **Detalhes do Usuário**
- Cabeçalho com avatar e informações
- Seções organizadas por tópicos
- Tabela de histórico com scroll horizontal em mobile
- Link para Google Maps

#### 5. **Configurações**
- Cards de status do sistema
- Seções de configuração clara
- Documentação e recursos
- Informações do sistema do usuário

#### 6. **Footer**
- Texto descritivo
- Borda superior em dourado
- Background escuro

## 📱 Responsividade

### Breakpoints
```
- Extra Large: 1400px+
- Large: 1024px - 1399px
- Medium: 768px - 1023px
- Small: 640px - 767px
- Extra Small: 320px - 639px
```

### Otimizações Mobile
- Fonte ajustada para 14-15px em telas pequenas
- Padding e margin reduzidos
- Menus colapsáveis
- Scroll horizontal em tabelas
- Touch-friendly (altura mínima dos elementos: 44px)
- Input com padding extra para evitar zoom do iOS

## 🎨 CSS Variables

Todas as cores, espaçamentos e transições utilizam CSS variables para facilitar manutenção:

```css
:root {
  --color-black: #1a1a1a;
  --color-gold: #d4af37;
  --color-gray-light: #f3f4f6;
  --spacing-md: 1rem;
  --transition: all 0.3s ease;
}
```

## 📂 Estrutura de Arquivos

```
frontend/
├── src/
│   ├── styles/
│   │   └── globals.css          # Estilos globais e responsivos
│   ├── pages/
│   │   ├── Dashboard.vue        # Dashboard com design novo
│   │   ├── Users.vue            # Página de usuários
│   │   ├── UserDetail.vue       # Detalhes do usuário
│   │   └── Settings.vue         # Configurações
│   ├── App.vue                  # Layout principal com header/footer
│   ├── main.js                  # Entry point (importa globals.css)
│   └── ...
├── index.html                    # HTML principal com favicon
└── ...
```

## 🖼️ Imagens Utilizadas

Todas as imagens estão localizadas em `/infra/img/`:

- **favicon.ico**: Ícone da aba (16x16px)
- **logo_197_Moniotora.png**: Logo do projeto (usado no header)

## 🚀 Como Usar

### Instalação
```bash
cd frontend
npm install
npm run dev
```

### Build para Produção
```bash
npm run build
```

## 🎯 Padrões de Design

### Animações
- Fade in ao carregar páginas
- Slide up ao abrir modais
- Hover effects nos botões e cards
- Spinner customizado com cores do tema

### Estados
- **Loading**: Spinner com mensagem
- **Error**: Card vermelho com ícone de aviso
- **Empty**: Mensagem centralizada
- **Success**: Estados implícitos (badges, cores)

### Tipografia
- Font Family: System fonts (-apple-system, Segoe UI, etc)
- Headings: Weight 600, line-height 1.2
- Body: Weight 400, line-height 1.6
- Font Smoothing: Antialiased

## 🔧 Personalizações Futuras

Para alterar as cores globalmente:

1. Edite as CSS variables em `globals.css` ou `index.html`
2. Atualize os temas nas páginas específicas se necessário
3. As mudanças serão refletidas em todo o site

## ♿ Acessibilidade

- ✅ Contraste adequado de cores
- ✅ Focus visible em elementos interativos
- ✅ Labels semânticas em formulários
- ✅ Elementos keyboard navigable
- ✅ Screen reader friendly

## 📊 Performance

- CSS Modules (scoped styles) por componente
- Lazy loading de rotas
- Otimizações de imagem (PNG, ICO)
- Sem dependências CSS desnecessárias

## 🐛 Suporte de Navegadores

- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+
- Mobile browsers modernos

---

**Última atualização**: 10 de Abril de 2026
