-- Q05 · CONFORMITE · Comptes reels sans statut. Sur les comptes reels et non
-- le perimetre : un compte sans statut ne passe pas le filtre de statut. = v_q05_comptes_sans_statut

select a.Id, a.Name, cast(a.CreatedDate as date) as creation
from {{ ref('int_compte_reel') }} as a
where a.Statut_du_Compte__c is null
