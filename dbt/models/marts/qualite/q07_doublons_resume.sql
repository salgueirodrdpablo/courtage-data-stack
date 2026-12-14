-- Q07 · Un compte par ligne, avec son niveau d'indice le plus fort.
-- C'est CE modele qui donne le compteur de Q07. = v_q07_doublons_resume

select Id, Name,
       min(niveau) as niveau, min(cle) as cle,
       max(statut) as statut, max(creation) as creation,
       max(nb_polices) as nb_polices, max(nb_contacts) as nb_contacts,
       max(joignable) as joignable
from {{ ref('q07_doublons') }}
group by Id, Name
