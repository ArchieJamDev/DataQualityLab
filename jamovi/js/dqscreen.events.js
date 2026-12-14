// -----------------------------------------------------------------------------
// DataQualityLab
// A jamovi module for questionnaire data-quality screening and evidence-based
// methodological decision support on careless responding and person fit.
//
// Copyright (C) 2026 Arquímedes De León Chacón Chacón
//
// This file is part of DataQualityLab, licensed under the GNU General Public
// License, version 3 or later. See https://www.gnu.org/licenses/.
// -----------------------------------------------------------------------------

// Scales: give every scale a default name ("Scale 2", ...) when the user adds
// it, as jamovi's own CFA does with factors.
// ES: Escalas: da a cada escala un nombre por defecto ("Escala 2", ...)
// cuando el usuario la agrega, como hace el CFA de jamovi con los factores.

const events = {

    onScalesChanged: function(ui) {
        ui.scales.applyToItems(0, (item, index) => {
            let value = item.controls[0].value();
            if ( ! value || value.trim() === '')
                item.controls[0].setValue(_('Dimension {0}').replace('{0}', index + 1));
            // The own range starts empty (the general range applies).
            // ES: El rango propio empieza vacío (aplica el rango general).
            for (let control of item.controls) {
                let name = control.getPropertyValue ? control.getPropertyValue('name') : null;
                if (name === 'blockRange' && (control.value() === null || control.value() === undefined))
                    control.setValue('');
            }
        });
    },

    // Attention checks: a new row gets an empty answer instead of a missing
    // value, which a String option does not accept.
    // ES: Ítems de atención: una fila nueva recibe una respuesta vacía en
    // lugar de un valor ausente, que una opción String no acepta.
    onAttentionChanged: function(ui) {
        ui.attnItems.applyToItems(0, (item, index) => {
            let value = item.controls[1].value();
            if (value === null || value === undefined)
                item.controls[1].setValue('');
        });
    }
};

module.exports = events;
