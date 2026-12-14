-- Perimetre du suivi : le perimetre de travail, sauf la consigne Ne_pas_contacter.
-- Population de reference de Q18. Traduction de v_compte_perimetre_suivi.

select a.*
from {{ ref('int_compte_perimetre') }} as a
where a.Statut_du_Compte__c <> 'Ne_pas_contacter'
