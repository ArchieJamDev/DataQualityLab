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
                item.controls[0].setValue(_('Scale {0}').replace('{0}', index + 1));
        });
    }
};

module.exports = events;
