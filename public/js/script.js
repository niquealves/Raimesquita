// =========================================
// ÁUDIO DO VÍDEO "4 ANOS DE HISTÓRIA"
// - Começa mudo (os navegadores bloqueiam som automático)
// - Assim que a pessoa tocar/clicar em qualquer lugar, o som liga
//   sozinho quando o vídeo estiver na tela
// - Sai da tela = silencia; volta = o som volta
// - Se a pessoa mutar no botão, respeitamos a escolha
// =========================================
document.addEventListener("DOMContentLoaded", () => {
  const ano = document.getElementById("year");
  if (ano) ano.textContent = new Date().getFullYear();

  // ---- Vídeo do topo (3D): loop à prova de falha ----
  // Alguns servidores não deixam o vídeo "voltar ao início" (falta suporte a Range).
  // Se isso acontecer (ou o vídeo congelar), trocamos para uma cópia na memória,
  // que sempre repete sem travar.
  const topo = document.getElementById("video-topo");
  let topoNaTela = true;
  if (topo) {
    let blobUrl = null, usandoBlob = false, ultimoT = -1, parado = 0;
    const fontes = Array.from(topo.querySelectorAll("source"));
    const cand = fontes.find((s) => topo.canPlayType(s.type));

    function baixarBlob() {
      if (blobUrl || !window.fetch || !cand) return;
      fetch(cand.getAttribute("src"))
        .then((r) => (r.ok ? r.blob() : null))
        .then((b) => { if (b) blobUrl = URL.createObjectURL(b); })
        .catch(() => {});
    }

    function recuperar() {
      if (blobUrl && !usandoBlob) {
        usandoBlob = true;
        topo.loop = true;
        topo.src = blobUrl;
        topo.load();
      } else {
        topo.currentTime = 0;
      }
      topo.play().catch(() => {});
    }

    // começa a baixar a cópia logo depois que a página carrega
    window.addEventListener("load", () => setTimeout(baixarBlob, 800));

    // "ended" só dispara quando o loop falhou
    topo.addEventListener("ended", () => { baixarBlob(); recuperar(); });

    // se pausar sozinho com o vídeo na tela, volta a tocar
    topo.addEventListener("pause", () => {
      if (!document.hidden && topoNaTela && !topo.ended) topo.play().catch(() => {});
    });

    // vigia: se o vídeo está "tocando" mas não anda, recupera
    setInterval(() => {
      if (document.hidden || !topoNaTela || topo.paused) { parado = 0; return; }
      if (Math.abs(topo.currentTime - ultimoT) < 0.01) parado++;
      else parado = 0;
      ultimoT = topo.currentTime;
      if (parado >= 3) { parado = 0; baixarBlob(); recuperar(); }
    }, 1000);

    if ("IntersectionObserver" in window) {
      new IntersectionObserver((en) => {
        en.forEach((e) => {
          topoNaTela = e.isIntersecting;
          if (topoNaTela) topo.play().catch(() => {});
          else topo.pause();
        });
      }, { threshold: 0.05 }).observe(topo);
    }
  }

  const video = document.getElementById("video-sonhos");
  const btnAudio = document.getElementById("btn-audio-sonhos");
  if (!video || !btnAudio) return;

  const icone = btnAudio.querySelector("i");
  let interagiu = false;       // a pessoa já tocou/clicou na página?
  let usuarioMutou = false;    // a pessoa mutou de propósito?
  let naTela = false;          // o vídeo está visível?

  function atualizarBotao() {
    icone.classList.toggle("ph-speaker-slash", video.muted);
    icone.classList.toggle("ph-speaker-high", !video.muted);
    btnAudio.setAttribute("aria-label", video.muted ? "Ativar som" : "Silenciar");
  }

  function ligarSom() {
    if (usuarioMutou || !interagiu) return;
    video.muted = false;
    video.volume = 1.0;
    const p = video.play();
    if (p && typeof p.catch === "function") {
      p.catch(() => {
        // navegador não deixou: volta pro mudo e segue tocando
        video.muted = true;
        video.play().catch(() => {});
        atualizarBotao();
      });
    }
    atualizarBotao();
  }

  function silenciar() {
    video.muted = true;
    atualizarBotao();
  }

  // Primeira interação da pessoa com a página libera o som
  function aoInteragir() {
    interagiu = true;
    if (naTela) ligarSom();
    ["click", "touchend", "keydown"].forEach((ev) =>
      window.removeEventListener(ev, aoInteragir)
    );
  }
  ["click", "touchend", "keydown"].forEach((ev) =>
    window.addEventListener(ev, aoInteragir, { passive: true })
  );

  // Liga o som só quando o vídeo aparece na tela
  if ("IntersectionObserver" in window) {
    const io = new IntersectionObserver(
      (entradas) => {
        entradas.forEach((e) => {
          naTela = e.isIntersecting;
          if (naTela) { video.play().catch(() => {}); ligarSom(); }
          else { silenciar(); video.pause(); }
        });
      },
      { threshold: 0.5 }
    );
    io.observe(video);
  }

  // Botão: liga/desliga e guarda a escolha da pessoa
  btnAudio.addEventListener("click", (e) => {
    e.stopPropagation();
    interagiu = true;
    if (video.muted) {
      usuarioMutou = false;
      video.muted = false;
      video.volume = 1.0;
      video.play().catch(() => {});
    } else {
      usuarioMutou = true;
      video.muted = true;
    }
    atualizarBotao();
  });

  atualizarBotao();
});
