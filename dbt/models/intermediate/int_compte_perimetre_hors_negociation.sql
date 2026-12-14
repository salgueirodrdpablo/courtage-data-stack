-- Population de reference de Q12, et NON un perimetre : un compte en negociation
-- reste dans le perimetre pour toutes les autres regles.
-- Traduction de v_compte_perimetre_hors_negociation.

select a.*
from {{ ref('int_compte_perimetre') }} as a
where a.Statut_du_Compte__c <> 'En négociation'
