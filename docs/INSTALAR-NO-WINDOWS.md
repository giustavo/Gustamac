# Como instalar o Gustamac partindo do Windows

Você vai precisar de: um **pendrive de 8 GB ou mais** (ele será apagado) e ~6 GB livres no Windows.

## 1. Baixar
1. Abra o repositório no navegador → clique em **Releases** (lado direito).
2. Na versão mais nova, baixe **todos** estes arquivos para a **mesma pasta** (ex.: `Downloads\Gustamac`):
   - `gustamac-1.0-amd64.iso.parte0`, `.parte1`, `.parte2` (quantas houver)
   - `gustamac-1.0-amd64.iso.sha256`
   - `juntar-iso.bat`
3. Dê dois cliques em **juntar-iso.bat**. Se o Windows avisar "proteger seu PC", clique em
   *Mais informações → Executar assim mesmo*. No fim deve aparecer **PRONTO! … está perfeita**.

## 2. Gravar no pendrive
**Rufus** (rufus.ie — versão portátil, não precisa instalar):
1. Dispositivo: seu pendrive · Seleção de boot: a `gustamac-1.0-amd64.iso`
2. Esquema de partição: **GPT** · Sistema de destino: **UEFI**
3. Clique **INICIAR** → se perguntar o modo, escolha **Gravar em modo Imagem DD**.

(Alternativa: **Ventoy** — instala uma vez no pendrive e depois é só copiar a ISO para ele.)

## 3. Testar antes de instalar (recomendado)
1. Com o notebook desligado, plugue o pendrive.
2. Ligue apertando **F12** repetidamente (ou use o furinho **Novo Button** na lateral → *Boot Menu*).
3. Escolha o pendrive (`EFI USB Device`). No menu, escolha **Experimentar ou instalar o Gustamac**.
4. No sistema live, abra o **Konsole** e rode o checklist de hardware:
   ```
   gustamac-hwcheck
   ```
   Ele testa Wi-Fi, som, microfone, Bluetooth, vídeo, teclas, touchpad, webcam, tampa etc. e salva um
   relatório na Área de Trabalho. Mande o relatório se algo falhar.

> Se a tela ficar preta, reinicie e escolha **modo seguro** no menu.
> O Secure Boot pode ficar **ligado**: o Gustamac usa o carregador assinado do Ubuntu.

## 4. Instalar
1. Clique no ícone **Instalar Gustamac** na Área de Trabalho.
2. Idioma, teclado (**Português (Brasil) ABNT2**), e então o disco:
   - **Apagar disco** → só Gustamac (mais simples e rápido).
   - **Instalar ao lado** → mantém o Windows e você escolhe no boot. Antes, no Windows, desative a
     *Inicialização rápida* (Painel de Controle → Opções de energia).
3. Crie seu usuário e senha → **Instalar** → reinicie e tire o pendrive.

## 5. Depois de instalar
- Conecte no Wi-Fi e abra a **Central de Apps** (Discover) para atualizar.
- Steam, Roblox, Firefox e Claude já estão na Dock.
- Teste de estresse (opcional): `gustamac-stress 180` no Konsole.
- Se uma atualização der problema: abra o **Timeshift** e restaure o ponto "Antes da atualização".
