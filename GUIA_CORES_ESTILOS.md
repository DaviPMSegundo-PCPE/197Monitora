# 🎨 Guia de Cores e Estilos - 197 Monitora

## Paleta de Cores

```css
Primary (Ouro):        #d4af37  🟡 Detalhes, bordas, hover principal
Primary (Ouro Light):  #c4a03a  🟡 Hover secundário

Black (Escuro):        #1a1a1a  ⬛ Fundo header/footer, textos principais
Dark:                  #2a2a2a  ⬛ Fundo alternativo escuro
White:                 #ffffff  ⚪ Cards, conteúdo branco

Gray (Light):          #f3f4f6  🩶 Fundo de página
Gray (Medium):         #e5e7eb  🩶 Divisores, inputs, backgrounds
Gray (Text):           #6b7280  🩶 Textos secundários
Gray (Dark):           #404040  🩶 Textos principais
```

## Componentes por Cor

### Header & Footer (Preto)
```
Background: #1a1a1a
Border: 3px solid #d4af37
Text: #ffffff / #e5e7eb
Logo: #d4af37
```

### Cards (Branco com acentos em Dourado)
```
Background: #ffffff
Shadow: 0 2px 8px rgba(0, 0, 0, 0.08)
Border-top: 4px solid #d4af37
Hover: transform translateY(-4px)
```

### Buttons
```
Primary:
  Background: #1a1a1a
  Border: 2px solid #1a1a1a
  Hover: border-color #d4af37

Secondary:
  Background: #ffffff
  Border: 2px solid #d4af37
  Hover: background #d4af37
```

### Avatars (Gradiente Dourado)
```
Background: linear-gradient(135deg, #d4af37, #c4a03a)
Color: #1a1a1a
```

### Status Badges
```
Ativo:
  Background: #d1fae5
  Color: #065f46

Inativo:
  Background: #fee2e2
  Color: #7f1d1d
```

### Inputs & Forms
```
Border: 2px solid #e5e7eb
Border-focus: 2px solid #d4af37
Shadow-focus: 0 0 0 3px rgba(212, 175, 55, 0.1)
```

## Espaçamentos Padrão

```
xs:  0.25rem  (4px)
sm:  0.5rem   (8px)
md:  1rem     (16px)
lg:  1.5rem   (24px)
xl:  2rem     (32px)
2xl: 2.5rem   (40px)
```

## Border Radius Padrão

```
sm: 4px     (pequenos elementos)
md: 6px     (inputs, botões)
lg: 8px     (cards, sections)
xl: 20px    (badges, avatares)
```

## Sombras Padrão

```
sm: 0 1px 2px rgba(0, 0, 0, 0.05)
md: 0 2px 8px rgba(0, 0, 0, 0.08)
lg: 0 8px 16px rgba(0, 0, 0, 0.12)
```

## Tipografia

### Headings
```
h1: font-size 2.5rem,  font-weight 600, line-height 1.2
h2: font-size 2rem,    font-weight 600, line-height 1.2
h3: font-size 1.5rem,  font-weight 600, line-height 1.2
h4: font-size 1.25rem, font-weight 600, line-height 1.2
h5: font-size 1.125rem, font-weight 600, line-height 1.2
h6: font-size 1rem,    font-weight 600, line-height 1.2
```

### Body Text
```
Regular: font-size 1rem, font-weight 400, line-height 1.6
Small:   font-size 0.875rem, font-weight 400
Label:   font-size 0.85rem, font-weight 700, text-transform uppercase
```

### Font Family
```
-apple-system,
BlinkMacSystemFont,
'Segoe UI',
Roboto,
Oxygen,
Ubuntu,
Cantarell,
'Helvetica Neue',
sans-serif
```

## Responsividade

### Breakpoints
```
Extra Large: 1400px+      (desktop full)
Large:       1024-1399px  (desktop)
Medium:      768-1023px   (tablet)
Small:       640-767px    (mobile landscape)
Extra Small: 320-639px    (mobile portrait)
```

## Animações

### Transições Padrão
```css
transition: all 0.3s ease;
```

### Keyframes Principais
```css
@keyframes fadeIn {
  from { opacity: 0; transform: translateY(10px); }
  to   { opacity: 1; transform: translateY(0); }
}

@keyframes spin {
  to { transform: rotate(360deg); }
}
```

## Estados Visuais

### Hover
```
Cards & Buttons: translateY(-4px), box-shadow lg
Links: color #c4a03a, text-decoration underline
Inputs: border #d4af37, box-shadow gold
```

### Focus
```
outline: 3px solid #d4af37
outline-offset: 2px
```

### Loading
```
Spinner: 50px (width/height)
Border: 4px solid #e5e7eb
Border-top-color: #d4af37
Animation: spin 1s linear infinite
```

### Error
```
Background: #fee2e2
Border-left: 4px solid #dc2626
Color: #7f1d1d
```

### Success / Active
```
Color: #10b981 (verde)
Background (badge): #d1fae5
```

## Componentes Especiais

### Card Header
```
Border-bottom: 2px solid #e5e7eb
Padding: 1.25rem
```

### Section Title
```
Font-size: 1.3rem
Margin-bottom: 1.5rem
Padding-bottom: 1rem
Border-bottom: 2px solid #e5e7eb
```

### Table Header
```
Background: #f3f4f6
Border-bottom: 2px solid #d4af37
Font-weight: 700
Text-transform: uppercase
Letter-spacing: 0.5px
```

### Logo Section
```
Height: 45px
Display: flex
Gap: 1rem
Brand Name Color: #d4af37
```

### Navigation Links
```
Color: #e5e7eb (idle)
Color: #d4af37 (hover/active)
Border-bottom: 3px solid transparent
Border-bottom-color: #d4af37 (active)
```

## Otimizações por Dispositivo

### Mobile (max-width: 768px)
- Font-size: 14-15px
- Padding: reduzido em 25%
- Margin: reduzido em 25%
- Min-touch-height: 44px
- Input font-size: 16px (evita zoom iOS)

### Desktop (min-width: 1024px)
- Font-size: 16px normal
- Padding: completo
- Margin: completo
- Hover effects ativados

---

**Use este guia para manter a consistência visual do projeto! 🎨**
