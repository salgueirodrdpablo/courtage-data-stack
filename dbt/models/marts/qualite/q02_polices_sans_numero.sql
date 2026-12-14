-- Q02 · BLOQUANT · Polices en cours sans numero, HORS LAMal et LCA
-- (numeros non obtenables aupres des assureurs). = v_q02_polices_sans_numero
-- PIEGE : LIKE de SQLite ignore la casse (« lamal », « LAMAL » pris aussi),
-- LIKE de DuckDB non. D'ou ILIKE.

select c.Id, c.Name, c.Status__c as statut_police,
       a.Name as compte, a.Statut_du_Compte__c as statut_compte
from {{ ref('stg_contract') }} as c
join {{ ref('int_compte_perimetre') }} as a on a.Id = c.Account__c
where c.N_de_Police__c is null
  and (c.Status__c = 'Active' or c.Status__c = 'Contrôle Réception' or c.Status__c is null)
  and coalesce(c.Name, '') not ilike '%LAMal%'
  and coalesce(c.Name, '') not ilike '%LCA%'
