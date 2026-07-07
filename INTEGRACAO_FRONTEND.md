# 🎨 Integração de Autenticação com Frontend Vue.js

## 📋 Visão Geral

Este guia mostra como integrar o sistema de autenticação do backend com o frontend Vue.js do projeto 197 Monitora.

---

## 🔧 Componentes Necessários

### 1️⃣ Serviço de Autenticação

Criar arquivo: `frontend/src/services/authService.js`

```javascript
import axios from 'axios';

const API_URL = process.env.VUE_APP_API_URL || 'http://localhost:8000';

const authService = {
  // Fazer login
  async login(login, password, orgao = 'policiacivil') {
    try {
      const response = await axios.post(`${API_URL}/api/auth/login`, {
        login,
        password,
        orgao
      });

      // Armazenar token
      if (response.data.access_token) {
        localStorage.setItem('access_token', response.data.access_token);
        localStorage.setItem('user_info', JSON.stringify(response.data.user_info));
        
        // Adicionar token ao header padrão
        axios.defaults.headers.common['Authorization'] = 
          `Bearer ${response.data.access_token}`;
      }

      return response.data;
    } catch (error) {
      throw error.response?.data?.detail || 'Erro ao fazer login';
    }
  },

  // Fazer logout
  logout() {
    localStorage.removeItem('access_token');
    localStorage.removeItem('user_info');
    delete axios.defaults.headers.common['Authorization'];
  },

  // Verificar se está autenticado
  isAuthenticated() {
    return !!localStorage.getItem('access_token');
  },

  // Obter token
  getToken() {
    return localStorage.getItem('access_token');
  },

  // Obter informações do usuário
  getUserInfo() {
    const info = localStorage.getItem('user_info');
    return info ? JSON.parse(info) : null;
  },

  // Verificar token
  async verifyToken() {
    try {
      const response = await axios.get(`${API_URL}/api/auth/verify`);
      return response.data;
    } catch (error) {
      this.logout();
      throw error;
    }
  },

  // Obter dados do usuário autenticado
  async getCurrentUser() {
    try {
      const response = await axios.get(`${API_URL}/api/auth/me`);
      return response.data;
    } catch (error) {
      this.logout();
      throw error;
    }
  }
};

export default authService;
```

### 2️⃣ Middleware de Autenticação

Criar arquivo: `frontend/src/router/authGuard.js`

```javascript
import authService from '@/services/authService';

export function setupAuthGuard(router) {
  router.beforeEach((to, from, next) => {
    // Rotas públicas que não requerem autenticação
    const publicRoutes = ['/login', '/public', '/'];

    // Verificar se é rota protegida
    const isProtected = !publicRoutes.includes(to.path);

    // Se está tentando acessar rota protegida
    if (isProtected) {
      // Verificar se tem token
      if (!authService.isAuthenticated()) {
        // Redirecionar para login
        next('/login');
        return;
      }

      // Token existe, permitir
      next();
    } else {
      // Rota pública
      if (to.path === '/login' && authService.isAuthenticated()) {
        // Se já está autenticado e tenta ir para login, redireciona para home
        next('/dashboard');
      } else {
        next();
      }
    }
  });
}
```

### 3️⃣ Componente de Login

Criar arquivo: `frontend/src/components/LoginForm.vue`

```vue
<template>
  <div class="login-container">
    <div class="login-card">
      <div class="logo">
        <h1>🔐 197 Monitora</h1>
        <p>Sistema de Monitoramento de Localização</p>
      </div>

      <form @submit.prevent="handleLogin">
        <div class="form-group">
          <label for="login">Login</label>
          <input
            id="login"
            v-model="form.login"
            type="text"
            placeholder="Seu login corporativo"
            required
            @keyup.enter="handleLogin"
          />
        </div>

        <div class="form-group">
          <label for="password">Senha</label>
          <input
            id="password"
            v-model="form.password"
            type="password"
            placeholder="Sua senha"
            required
            @keyup.enter="handleLogin"
          />
        </div>

        <div class="form-group">
          <label for="orgao">Órgão</label>
          <select id="orgao" v-model="form.orgao">
            <option value="policiacivil">Polícia Civil</option>
            <option value="policiamilitar">Polícia Militar</option>
            <option value="outro">Outro</option>
          </select>
        </div>

        <div v-if="error" class="error-message">
          ⚠️ {{ error }}
        </div>

        <button
          type="submit"
          :disabled="isLoading"
          class="login-button"
        >
          <span v-if="isLoading">Autenticando...</span>
          <span v-else>Entrar</span>
        </button>

        <div class="login-info">
          <p>💡 Dica: Use suas credenciais corporativas</p>
        </div>
      </form>
    </div>
  </div>
</template>

<script>
import authService from '@/services/authService';

export default {
  name: 'LoginForm',
  data() {
    return {
      form: {
        login: '',
        password: '',
        orgao: 'policiacivil'
      },
      isLoading: false,
      error: null
    };
  },
  methods: {
    async handleLogin() {
      this.isLoading = true;
      this.error = null;

      try {
        // Fazer login
        const response = await authService.login(
          this.form.login,
          this.form.password,
          this.form.orgao
        );

        console.log('Login bem-sucedido:', response);

        // Redirecionar para dashboard
        this.$router.push('/dashboard');
      } catch (err) {
        console.error('Erro ao fazer login:', err);
        this.error = err.message || 'Erro ao fazer login. Tente novamente.';
      } finally {
        this.isLoading = false;
      }
    }
  }
};
</script>

<style scoped>
.login-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.login-card {
  background: white;
  border-radius: 10px;
  box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
  padding: 40px;
  width: 100%;
  max-width: 400px;
}

.logo {
  text-align: center;
  margin-bottom: 30px;
}

.logo h1 {
  font-size: 28px;
  margin: 0;
  color: #333;
}

.logo p {
  color: #666;
  font-size: 14px;
  margin: 10px 0 0 0;
}

.form-group {
  margin-bottom: 20px;
}

label {
  display: block;
  margin-bottom: 8px;
  font-weight: 600;
  color: #333;
  font-size: 14px;
}

input, select {
  width: 100%;
  padding: 12px;
  border: 1px solid #ddd;
  border-radius: 5px;
  font-size: 14px;
  box-sizing: border-box;
  transition: border-color 0.3s;
}

input:focus, select:focus {
  outline: none;
  border-color: #667eea;
}

.error-message {
  background-color: #fee;
  color: #c33;
  padding: 12px;
  border-radius: 5px;
  margin-bottom: 20px;
  font-size: 14px;
}

.login-button {
  width: 100%;
  padding: 12px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border: none;
  border-radius: 5px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: transform 0.2s;
}

.login-button:hover:not(:disabled) {
  transform: translateY(-2px);
}

.login-button:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.login-info {
  text-align: center;
  margin-top: 20px;
  color: #666;
  font-size: 12px;
}
</style>
```

### 4️⃣ Atualizar main.js

```javascript
import { createApp } from 'vue';
import App from './App.vue';
import router from './router';
import { setupAuthGuard } from './router/authGuard';
import authService from './services/authService';
import axios from 'axios';

// Configurar axios com token si existir
const token = authService.getToken();
if (token) {
  axios.defaults.headers.common['Authorization'] = `Bearer ${token}`;
}

// Interceptador para renovar token em caso de erro 401
axios.interceptors.response.use(
  response => response,
  error => {
    if (error.response?.status === 401) {
      authService.logout();
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

const app = createApp(App);

// Setup de autenticação
setupAuthGuard(router);

app.use(router);
app.mount('#app');
```

### 5️⃣ Componente de Perfil de Usuário

Criar arquivo: `frontend/src/components/UserProfile.vue`

```vue
<template>
  <div class="user-profile">
    <div v-if="user">
      <h3>👤 {{ user.login }}</h3>
      <p>Órgão: {{ user.orgao }}</p>
      <button @click="handleLogout" class="logout-button">
        🚪 Logout
      </button>
    </div>
    <div v-else>
      <p>Carregando...</p>
    </div>
  </div>
</template>

<script>
import authService from '@/services/authService';

export default {
  name: 'UserProfile',
  data() {
    return {
      user: null
    };
  },
  mounted() {
    this.loadUserInfo();
  },
  methods: {
    loadUserInfo() {
      this.user = authService.getUserInfo();
    },
    handleLogout() {
      authService.logout();
      this.$router.push('/login');
    }
  }
};
</script>

<style scoped>
.user-profile {
  background: #f5f5f5;
  padding: 15px;
  border-radius: 5px;
  text-align: center;
}

h3 {
  margin: 0 0 10px 0;
}

p {
  color: #666;
  font-size: 14px;
  margin: 5px 0;
}

.logout-button {
  background: #dc3545;
  color: white;
  border: none;
  padding: 10px 20px;
  border-radius: 5px;
  cursor: pointer;
  margin-top: 10px;
}

.logout-button:hover {
  background: #c82333;
}
</style>
```

---

## 📝 Exemplo: Componente Protegido

```vue
<template>
  <div class="dashboard">
    <header>
      <h1>Dashboard</h1>
      <UserProfile />
    </header>

    <main>
      <h2>Bem-vindo!</h2>
      <p v-if="user">
        Olá, <strong>{{ user.login }}</strong>!
        Você está conectado ao sistema 197 Monitora.
      </p>

      <!-- Conteúdo do dashboard aqui -->
    </main>
  </div>
</template>

<script>
import UserProfile from '@/components/UserProfile.vue';
import authService from '@/services/authService';

export default {
  name: 'Dashboard',
  components: {
    UserProfile
  },
  data() {
    return {
      user: null
    };
  },
  mounted() {
    this.user = authService.getUserInfo();
  }
};
</script>
```

---

## 🗺️ Estrutura de Rotas

Atualizar: `frontend/src/router/index.js`

```javascript
import { createRouter, createWebHistory } from 'vue-router';
import LoginForm from '@/components/LoginForm.vue';
import Dashboard from '@/views/Dashboard.vue';

const routes = [
  {
    path: '/login',
    name: 'Login',
    component: LoginForm
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard,
    meta: { requiresAuth: true }
  },
  {
    path: '/users',
    name: 'Users',
    component: () => import('@/views/Users.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/',
    redirect: '/dashboard'
  }
];

const router = createRouter({
  history: createWebHistory(),
  routes
});

export default router;
```

---

## 🌍 Configuração de Variáveis de Ambiente

Criar arquivo: `frontend/.env.local`

```
VUE_APP_API_URL=http://localhost:8000
VUE_APP_API_TIMEOUT=30000
VUE_APP_JWT_STORAGE_KEY=access_token
```

---

## 🧪 Testando a Integração

### 1. Iniciar Backend

```bash
cd /home/davi/projetos/197Monitora/backend
python -m uvicorn src.api:app --reload --host 127.0.0.1 --port 8000
```

### 2. Iniciar Frontend

```bash
cd /home/davi/projetos/197Monitora/frontend
npm run dev
```

### 3. Testar Login

1. Acessar `http://localhost:5173` (ou porta do Vite)
2. Clique em "Entrar"
3. Preencha com credenciais válidas
4. Deve redirecionar para dashboard
5. Verificar token em `localStorage`

```javascript
// No console do navegador:
localStorage.getItem('access_token')
localStorage.getItem('user_info')
```

---

## 🔒 Interceptadores de Requisições

Exemplo de uso com interceptadores do Axios:

```javascript
import axios from 'axios';
import authService from '@/services/authService';

export const setupAxiosInterceptors = () => {
  // Request interceptor
  axios.interceptors.request.use(
    config => {
      const token = authService.getToken();
      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }
      return config;
    },
    error => Promise.reject(error)
  );

  // Response interceptor
  axios.interceptors.response.use(
    response => response,
    error => {
      if (error.response?.status === 401) {
        authService.logout();
        // Redirecionar para login
        window.location.href = '/login';
      }
      return Promise.reject(error);
    }
  );
};
```

---

## 📚 Referências de Componentes

| Arquivo | Descrição |
|---------|-----------|
| `authService.js` | 🔐 Serviço de autenticação |
| `authGuard.js` | 🛡️ Middleware de proteção |
| `LoginForm.vue` | 📝 Componente de login |
| `UserProfile.vue` | 👤 Perfil do usuário |

---

## ✅ Checklist de Integração

- [ ] ✅ Criou `authService.js`
- [ ] ✅ Criou `authGuard.js`
- [ ] ✅ Criou `LoginForm.vue`
- [ ] ✅ Atualizou `main.js`
- [ ] ✅ Configurou rotas protegidas
- [ ] ✅ Instalou dependências (`npm install`)
- [ ] ✅ Testou login com credenciais válidas
- [ ] ✅ Verificou token em localStorage
- [ ] ✅ Testou proteção de rotas
- [ ] ✅ Testou logout

---

🎉 **Integração com frontend concluída!**
