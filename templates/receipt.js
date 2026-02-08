/**
 * Receipt Viewer - Browser Moderno Edition
 * @version 4.0 - ES6+ con const/let, arrow functions, template literals
 */

console.log('🧺 Express Clean - Receipt Viewer v4.0');

// ============================================
// GESTIONE MODAL
// ============================================

const showModal = (icon, title, content) => {
    const overlay = document.getElementById('modalOverlay');
    const modalIcon = document.getElementById('modalIcon');
    const modalTitle = document.getElementById('modalTitle');
    const modalBody = document.getElementById('modalBody');
    
    if (!overlay) {
        console.error('❌ Modal overlay not found!');
        return;
    }
    
    modalIcon.textContent = icon;
    modalTitle.textContent = title;
    modalBody.innerHTML = content;
    
    overlay.classList.add('active');
    document.body.style.overflow = 'hidden';
};

const closeModal = () => {
    const overlay = document.getElementById('modalOverlay');
    if (overlay) {
        overlay.classList.remove('active');
        document.body.style.overflow = '';
    }
};

// ============================================
// HELPERS
// ============================================

const createDetailRow = (label, value, valueStyle = '') => {
    const style = valueStyle ? `style="${valueStyle}"` : '';
    return `
        <div class="detail-row">
            <span class="detail-label">${label}</span>
            <span class="detail-value" ${style}>${value}</span>
        </div>
    `;
};

const createInfoBox = (type, icon, title, text) => `
    <div class="modal-info-box ${type}">
        <strong>${icon} ${title}</strong>
        ${text}
    </div>
`;

// ============================================
// BUILDERS - Pattern Polimorfismo Funzionale
// ============================================

const buildScontrinoModal = (data) => {
    const [numero, dataOra] = data.split('|');
    
    const content = 
        createDetailRow('Numero Scontrino', numero) +
        createDetailRow('Data e Ora', dataOra) +
        createInfoBox(
            'info',
            'ℹ️',
            'Informazione',
            'Questo scontrino è stato generato dal sistema Express Clean.'
        );
    
    showModal('📋', 'Dettagli Scontrino', content);
};

const buildClienteModal = (data) => {
    const [codice, nome, telefono] = data.split('|');
    
    const content = 
        createDetailRow('Codice Cliente', codice) +
        createDetailRow('Nome Completo', nome) +
        createDetailRow('Telefono', telefono) +
        createInfoBox(
            'info',
            '📋',
            'Nota',
            'Anagrafica cliente registrata nel gestionale Express Clean.'
        );
    
    showModal('👤', 'Informazioni Cliente', content);
};

const buildCapoModal = (data) => {
    const [tipo, colore, marca] = data.split('|');
    
    const content = 
        createDetailRow('Tipo Capo', tipo) +
        createDetailRow('Colore', colore) +
        createDetailRow('Marca', marca) +
        createInfoBox(
            'warning',
            '⚙️',
            'Stato Lavorazione',
            'Le lavorazioni applicate a questo capo sono elencate sotto.'
        );
    
    showModal('🧥', 'Dettaglio Capo', content);
};

const buildLavorazioneModal = (data) => {
    const [tipo, prezzo, capo] = data.split('|');
    
    const content = 
        createDetailRow('Tipo Lavorazione', tipo) +
        createDetailRow('Importo', prezzo, 'color: #38a169; font-size: 22px; font-weight: 700;') +
        createDetailRow('Applicata al Capo', capo) +
        createInfoBox(
            'info',
            '📌',
            'Dettaglio',
            'Lavorazione eseguita con standard di qualità professionale.'
        );
    
    showModal('⚙️', 'Dettaglio Lavorazione', content);
};

const buildPagamentoModal = (data) => {
    const [tipo, importo] = data.split('|');
    
    const content = 
        createDetailRow('Metodo di Pagamento', tipo) +
        createDetailRow('Importo Pagato', importo, 'color: #38a169; font-size: 28px; font-weight: 700;') +
        createInfoBox(
            'success',
            '✓',
            'Confermato',
            'Pagamento registrato correttamente nel sistema.'
        );
    
    showModal('💳', 'Dettaglio Pagamento', content);
};

const buildTotaleModal = (data) => {
    const [totaleStr, ivaStr] = data.split('|');
    
    const totaleClean = totaleStr.replace('€', '').replace(',', '.').trim();
    const ivaClean = ivaStr.replace('IVA', '').replace('%', '').trim();
    
    const totale = parseFloat(totaleClean);
    const iva = parseInt(ivaClean);
    
    if (isNaN(totale) || isNaN(iva)) {
        showModal('💰', 'Errore', '<p>Impossibile calcolare il totale</p>');
        return;
    }
    
    const imponibile = totale / (1 + iva / 100);
    const importoIva = totale - imponibile;
    
    const content = 
        createDetailRow('Imponibile', `€${imponibile.toFixed(2)}`) +
        createDetailRow(`IVA (${iva}%)`, `€${importoIva.toFixed(2)}`) +
        `<div class="detail-row totale-finale">
            <span class="detail-label">TOTALE DOCUMENTO</span>
            <span class="detail-value">€${totale.toFixed(2)}</span>
        </div>` +
        createInfoBox(
            'info',
            '📊',
            'Riepilogo Fiscale',
            'Importo comprensivo di IVA. Documento fiscalmente valido.'
        );
    
    showModal('💰', 'Riepilogo Totale', content);
};

// ============================================
// MAPPA POLIMORFISMO (Type → Function)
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
// GESTORE EVENTI
// ============================================

const handleClick = (event) => {
    // Trova elemento con data-type risalendo l'albero DOM
    let target = event.target;
    
    while (target && target !== document.body) {
        const type = target.dataset.type;
        const info = target.dataset.info;
        
        if (type && info) {
            // Feedback visivo
            target.style.transform = 'scale(0.98)';
            setTimeout(() => target.style.transform = '', 150);
            
            // Polimorfismo: chiama la funzione giusta dalla mappa
            const builderFunction = MODAL_BUILDERS[type];
            
            if (builderFunction) {
                builderFunction(info);
                
                // Previeni propagazione per lavorazioni
                if (type === 'LAVORAZIONE') {
                    event.stopPropagation();
                }
            } else {
                console.warn(`⚠️ Nessun builder per tipo: ${type}`);
            }
            
            return;
        }
        
        target = target.parentNode;
    }
};

// ============================================
// ANIMAZIONI
// ============================================

const initAnimations = () => {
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
};

// ============================================
// INIZIALIZZAZIONE
// ============================================

const init = () => {
    console.log('📊 Inizializzazione Receipt Viewer...');
    
    // Setup chiusura modal con ESC
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') closeModal();
    });
    
    // Click fuori modal per chiudere
    const overlay = document.getElementById('modalOverlay');
    if (overlay) {
        overlay.addEventListener('click', (e) => {
            if (e.target.id === 'modalOverlay') closeModal();
        });
    }
    
    // Attacca eventi a tutti gli elementi cliccabili
    const elements = document.querySelectorAll('[data-type]');
    elements.forEach((element) => {
        element.addEventListener('click', handleClick);
        element.style.cursor = 'pointer';
    });
    
    console.log(`✅ Trovati ${elements.length} elementi cliccabili`);
    console.log('🚀 Sistema pronto!');
    
    // Avvia animazioni
    initAnimations();
};

// ============================================
// AVVIO
// ============================================

document.addEventListener('DOMContentLoaded', init);

// API pubblica
window.receiptViewer = {
    showModal,
    closeModal,
    version: '4.0'
};