/**
 * Receipt Viewer - Versione Funzionale
 * Ogni tipo di elemento ha la sua funzione specifica
 * 
 * @version 3.0 - Functional Edition
 */

console.log('🧺 Express Clean - Receipt Viewer v3.0');
console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

// ============================================
// GESTIONE MODAL
// ============================================

function showModal(icon, title, content) {
    const overlay = document.getElementById('modalOverlay');
    const modalIcon = document.getElementById('modalIcon');
    const modalTitle = document.getElementById('modalTitle');
    const modalBody = document.getElementById('modalBody');
    
    modalIcon.textContent = icon;
    modalTitle.textContent = title;
    modalBody.innerHTML = content;
    
    overlay.classList.add('active');
    document.body.style.overflow = 'hidden';
}

function closeModal() {
    const overlay = document.getElementById('modalOverlay');
    overlay.classList.remove('active');
    document.body.style.overflow = '';
}

// ============================================
// HELPERS PER CREARE HTML
// ============================================

function createDetailRow(label, value, valueStyle = '') {
    const style = valueStyle ? `style="${valueStyle}"` : '';
    return `
        <div class="detail-row">
            <span class="detail-label">${label}</span>
            <span class="detail-value" ${style}>${value}</span>
        </div>
    `;
}

function createInfoBox(type, icon, title, text) {
    return `
        <div class="modal-info-box ${type}">
            <strong>${icon} ${title}</strong>
            ${text}
        </div>
    `;
}

// ============================================
// BUILDERS - UNA FUNZIONE PER TIPO
// ============================================

function buildScontrinoModal(data) {
    const [numero, dataOra] = data.split('|');
    
    const content = 
        createDetailRow('Numero Scontrino', numero) +
        createDetailRow('Data e Ora', dataOra) +
        createInfoBox(
            'info',
            'ℹ️',
            'Informazione',
            'Questo scontrino è stato generato dal sistema di gestione Express Clean.'
        );
    
    showModal('📋', 'Dettagli Scontrino', content);
}

function buildClienteModal(data) {
    const [codice, nome, telefono] = data.split('|');
    
    const content = 
        createDetailRow('Codice Cliente', codice) +
        createDetailRow('Nome Completo', nome) +
        createDetailRow('Telefono', telefono) +
        createInfoBox(
            'info',
            '📋',
            'Nota',
            'Per modificare i dati del cliente, accedere alla sezione Anagrafica Clienti.'
        );
    
    showModal('👤', 'Informazioni Cliente', content);
}

function buildCapoModal(data) {
    const [tipo, colore, marca] = data.split('|');
    
    const content = 
        createDetailRow('Tipo Capo', tipo) +
        createDetailRow('Colore', colore) +
        createDetailRow('Marca', marca) +
        createInfoBox(
            'warning',
            '⚙️',
            'Stato Lavorazione',
            'Capo in lavorazione. Le operazioni sono elencate sotto questo articolo nello scontrino.'
        );
    
    showModal('🧥', 'Dettaglio Capo', content);
}

function buildLavorazioneModal(data) {
    const [tipo, prezzo, capo] = data.split('|');
    
    const content = 
        createDetailRow('Tipo Lavorazione', tipo) +
        createDetailRow(
            'Importo',
            prezzo,
            'color: #38a169; font-size: 22px; font-weight: 700;'
        ) +
        createDetailRow('Applicata al Capo', capo) +
        createInfoBox(
            'info',
            '📌',
            'Dettaglio',
            'Questa lavorazione fa parte del servizio richiesto per il capo specificato.'
        );
    
    showModal('⚙️', 'Dettaglio Lavorazione', content);
}

function buildPagamentoModal(data) {
    const [tipo, importo] = data.split('|');
    
    const content = 
        createDetailRow('Metodo di Pagamento', tipo) +
        createDetailRow(
            'Importo Pagato',
            importo,
            'color: #38a169; font-size: 28px; font-weight: 700;'
        ) +
        createInfoBox(
            'success',
            '✓',
            'Confermato',
            'Pagamento registrato correttamente nel sistema gestionale.'
        );
    
    showModal('💳', 'Dettaglio Pagamento', content);
}

function buildTotaleModal(data) {
    // Split dati
    const parts = data.split('|');
    
    if (parts.length < 2) {
        console.error('❌ Dati totale incompleti:', data);
        showModal('💰', 'Errore', '<p>Dati non validi</p>');
        return;
    }
    
    const totaleStr = parts[0];
    const ivaStr = parts[1];
    
    // Pulizia e parsing
    const totaleClean = totaleStr
        .replace('€', '')
        .replace(',', '.')
        .replace('EUR', '')
        .trim();
    
    const ivaClean = ivaStr
        .replace('IVA', '')
        .replace('%', '')
        .trim();
    
    const totale = parseFloat(totaleClean);
    const iva = parseInt(ivaClean);
    
    // Validazione
    if (isNaN(totale)) {
        console.error('❌ Totale non valido:', totaleStr, '→', totaleClean, '→', totale);
        showModal('💰', 'Errore', `<p>Impossibile leggere il totale: "${totaleStr}"</p>`);
        return;
    }
    
    if (isNaN(iva)) {
        console.error('❌ IVA non valida:', ivaStr, '→', ivaClean, '→', iva);
        showModal('💰', 'Errore', `<p>Impossibile leggere l'IVA: "${ivaStr}"</p>`);
        return;
    }
    
    // Calcoli
    const imponibile = totale / (1 + iva / 100);
    const importoIva = totale - imponibile;
    
    // Formattazione
    const formatEuro = (val) => `€${val.toFixed(2)}`;
    
    // Costruzione contenuto
    const content = 
        createDetailRow('Imponibile', formatEuro(imponibile)) +
        createDetailRow(`IVA (${iva}%)`, formatEuro(importoIva)) +
        `<div class="detail-row totale-finale">
            <span class="detail-label">TOTALE DOCUMENTO</span>
            <span class="detail-value">${formatEuro(totale)}</span>
        </div>` +
        createInfoBox(
            'info',
            '📊',
            'Riepilogo Fiscale',
            'Importo comprensivo di IVA come da normativa vigente. Documento valido ai fini fiscali.'
        );
    
    showModal('💰', 'Riepilogo Totale', content);
}

// ============================================
// MAPPA TIPO → FUNZIONE (Polimorfismo!)
// ============================================

const MODAL_BUILDERS = {
    'SCONTRINO': buildScontrinoModal,
    'CLIENTE': buildClienteModal,
    'CAPO': buildCapoModal,
    'LAVORAZIONE': buildLavorazioneModal,
    'PAGAMENTO': buildPagamentoModal,
    'TOTALE': buildTotaleModal
};

// ============================================
// GESTORE EVENTI - UNA SOLA FUNZIONE
// ============================================

function handleClick(event) {
    // Trova elemento cliccato
    const element = event.target.closest('[data-type]');
    if (!element) return;
    
    // Leggi tipo e dati
    const type = element.dataset.type;
    const data = element.dataset.info;
    
    if (!type || !data) {
        console.warn('⚠️  Elemento senza type o info:', element);
        return;
    }
    
    // Feedback visivo
    addClickFeedback(element);
    
    // POLIMORFISMO: chiama la funzione giusta!
    const builderFunction = MODAL_BUILDERS[type];
    
    if (builderFunction) {
        builderFunction(data);
        
        // Previeni propagazione per lavorazioni
        if (type === 'LAVORAZIONE') {
            event.stopPropagation();
        }
    } else {
        console.warn(`⚠️  Nessun builder per tipo: ${type}`);
    }
}

function addClickFeedback(element) {
    // Rimuovi feedback precedenti
    document.querySelectorAll('.clicked').forEach(el => {
        el.classList.remove('clicked');
    });
    
    // Aggiungi feedback nuovo
    element.classList.add('clicked');
    element.style.transform = 'scale(0.98)';
    
    setTimeout(() => {
        element.style.transform = '';
    }, 150);
}

// ============================================
// INIZIALIZZAZIONE
// ============================================

function init() {
    console.log('📊 Dati scontrino:', scontrinoData);
    
    // Setup chiusura modal
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') closeModal();
    });
    
    document.getElementById('modalOverlay').addEventListener('click', (e) => {
        if (e.target.id === 'modalOverlay') closeModal();
    });
    
    // Trova elementi cliccabili
    const elements = document.querySelectorAll('[data-type]');
    console.log(`🎯 Trovati ${elements.length} elementi cliccabili:`);
    
    // Attacca gestore eventi
    elements.forEach((element, index) => {
        element.addEventListener('click', handleClick);
        console.log(`  ${index + 1}. ${element.dataset.type}`);
    });
    
    // Animazioni
    initAnimations();
    
    console.log('🚀 Sistema pronto!');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
}

function initAnimations() {
    const elements = document.querySelectorAll('.info-box, .capo, .pagamento, .totale-section');
    
    elements.forEach((element, index) => {
        element.style.opacity = '0';
        element.style.transform = 'translateY(20px)';
        
        setTimeout(() => {
            element.style.transition = 'all 0.5s ease-out';
            element.style.opacity = '1';
            element.style.transform = 'translateY(0)';
        }, index * 100);
    });
}

// ============================================
// UTILITY
// ============================================

function formatCurrency(amount) {
    return new Intl.NumberFormat('it-IT', {
        style: 'currency',
        currency: 'EUR'
    }).format(amount);
}

// ============================================
// AVVIO
// ============================================

document.addEventListener('DOMContentLoaded', init);

// API pubblica
window.receiptViewer = {
    showModal,
    closeModal,
    formatCurrency
};