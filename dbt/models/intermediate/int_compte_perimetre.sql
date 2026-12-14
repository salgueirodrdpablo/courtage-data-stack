-- Perimetre de travail : les comptes reels dont le statut nous concerne.
-- Traduction de v_compte_perimetre. Comparaison exacte (casse et accents compris).

select a.*
from {{ ref('int_compte_reel') }} as a
where a.Statut_du_Compte__c in ('Actif', 'Ne_pas_contacter', 'À l''étranger', 'En négociation')
