#include "heuristic.h"
#include "otello.h"

static unsigned int iteracion = 0;
 
unsigned int GetCalls() 
{
    return iteracion;
}
//convertimos las filas y columnas a indices de 0 a 7
int rowToIndex(char r) { return r - '1'; }
int colToIndex(char c) { return c - 'A'; }

//direcciones para comprobar las 8 casillas vecinas.
static const int DF[8] = {-1, -1, -1,  0, 0,  1, 1, 1};
static const int DC[8] = {-1,  0,  1, -1, 1, -1, 0, 1};

//comprueba que una posicion este dentro del tablero
static inline bool Dentro(int f, int c)
{
    return f >= 0 && f < 8 && c >= 0 && c < 8;
}

//buscamos fichas estables en las esquina (las fichas consecutivas en las esquinas no pueden ser volteadas por el rival)
static void MarcarEstablesBordes(int g[8][8], bool est[8][8])
{
    const int EF[4] = {0, 0, 7, 7};
    const int EC[4] = {0, 7, 0, 7};
    for (int i = 0; i < 4; i++)
    {
        int quien = g[EF[i]][EC[i]];
        if (quien == 0) continue;           
        int df = (EF[i] == 0) ? 1 : -1;    
        int dc = (EC[i] == 0) ? 1 : -1;

        //recorremos el borde horizontal
        for (int c = EC[i]; Dentro(EF[i], c) && g[EF[i]][c] == quien; c += dc)
            est[EF[i]][c] = true;

        //recorremos el borde vertical
        for (int f = EF[i]; Dentro(f, EC[i]) && g[f][EC[i]] == quien; f += df)
            est[f][EC[i]] = true;
    }
}



float h(Player pl,Board b)
{
    iteracion++;
    if(pl == Daniel)
    {

        /*
        * heuristica 1: CONTROL DEL TABLERO
        *
        * esta heuristica busca conseguir una buena posicion
        * controlando las zonas importantes del tablero.
        *
        * para ello:
        * - da mucha importancia a conseguir las esquinas
        * - penaliza las casillas cercanas a esquinas vacias
        * - premia las fichas estables que salen de las esquinas
        * - intenta tener mas movimientos disponibles que el rival
        * - penaliza tener fichas expuestas junto a casillas vacias
        *
        * ademas, cambia su estrategia segun avance la partida:
        * al principio prioriza la movilidad y tener menos fichas
        * expuestas, mientras que al final busca tener mas fichas.
        *
        * objetivo: controlar el tablero y evitar que el rival
        * consiga posiciones ventajosas.
        */

        Token yo = Tk(pl);
        Token rv = Tk(Opponent(pl));

        //copiamos el tablero (1 = nuestras fichas, -1 = fichas oponente, 0 = casilla vacia)
        int g[8][8];
        int mias = 0, suyas = 0;
        for (int f = 0; f < 8; f++)
            for (int c = 0; c < 8; c++)
            {
                Token t = b.Content(Square(char('1' + f), char('A' + c)));
                if (t == yo)      { g[f][c] =  1; mias++; }
                else if (t == rv) { g[f][c] = -1; suyas++; }
                else                g[f][c] =  0;
            }
        int vacias = 64 - mias - suyas;
        
        //calculamos los movimientos que tenemos disponibles, contra más tengamos mejor
        int miMov = (int) b.ValidMoves(pl).size();
        int suMov = (int) b.ValidMoves(Opponent(pl)).size();

        //si nadie puede mover, la partida termina
        if (miMov == 0 && suMov == 0)
        {
            if (mias > suyas) return  1000000.0f + (mias - suyas);
            if (mias < suyas) return -1000000.0f + (mias - suyas);
            return 0.0f;                       
        }

        //esquinas
        const int EF[4] = {0, 0, 7, 7};
        const int EC[4] = {0, 7, 0, 7};
        int esquinas = 0;
        for (int i = 0; i < 4; i++) esquinas += g[EF[i]][EC[i]];

        int peligro = 0;
        for (int i = 0; i < 4; i++)
        {
            //casillas peligrosas (penalizar las casillas cercanas a las esquinas vacias)
            if (g[EF[i]][EC[i]] != 0) continue;
            int df = (EF[i] == 0) ? 1 : -1;
            int dc = (EC[i] == 0) ? 1 : -1;
            peligro += 2 * g[EF[i] + df][EC[i] + dc];   
            peligro +=     g[EF[i]][EC[i] + dc];        
            peligro +=     g[EF[i] + df][EC[i]];        
        }

        //fichas estables
        bool est[8][8] = {{false}};
        MarcarEstablesBordes(g, est);
        int estables = 0;
        for (int f = 0; f < 8; f++)
            for (int c = 0; c < 8; c++)
                if (est[f][c]) estables += g[f][c];

        //fichas frontera (fichas que tienen alguna casilla vacia al lado, buscamos menos)
        int miFront = 0, suFront = 0;
        for (int f = 0; f < 8; f++)
            for (int c = 0; c < 8; c++)
            {
                if (g[f][c] == 0) continue;
                for (int d = 0; d < 8; d++)
                {
                    int nf = f + DF[d], nc = c + DC[d];
                    if (Dentro(nf, nc) && g[nf][nc] == 0)
                    {
                        if (g[f][c] == 1) miFront++; else suFront++;
                        break;
                    }
                }
            }

        //movilidad (comparar nuestro movimientos contra los del rival)
        float mov = 0.0f;
        if (miMov + suMov > 0)
            mov = 100.0f * (miMov - suMov) / (miMov + suMov);
        if (suMov == 0) mov += 50.0f;
        if (miMov == 0) mov -= 50.0f;

        //frontera
        float front = 0.0f;
        if (miFront + suFront > 0)
            front = -100.0f * (miFront - suFront) / (miFront + suFront);

        float fichas = 100.0f * (mias - suyas) / (mias + suyas);

        //diferentes fases de la partirda
        float wFichas, wMov, wFront;
        if (vacias > 40)      { wFichas = -2.0f; wMov = 10.0f; wFront = 6.0f; }  
        else if (vacias > 14) { wFichas =  1.0f; wMov =  8.0f; wFront = 5.0f; }  
        else                  { wFichas = 12.0f; wMov =  4.0f; wFront = 1.0f; }  

        //sumamos los factores para así poder evaluar el tablero
        return 3000.0f * esquinas     
            - 1000.0f * peligro       
            +  400.0f * estables      
            + wMov    * mov
            + wFront  * front
            + wFichas * fichas;
    } else
    {   

        /*
        * heuristica 2: PESOS DINAMICOS Y CONTROL DEL RIVAL
        *
        * esta heuristica utiliza una matriz que asigna un valor
        * a cada casilla segun su importancia en el tablero
        *
        * para ello:
        * - premia las esquinas y penaliza las casillas peligrosas
        * - actualiza los pesos de las casillas cercanas cuando
        *   una esquina ya esta ocupada
        * - intenta tener mas movimientos disponibles que el rival
        * - compara las mejores casillas disponibles para ambos,
        *   intentando evitar que el rival tenga buenas jugadas
        *
        * tambien adapta su estrategia a la fase de la partida:
        * al principio busca buenas posiciones, en el medio
        * intenta limitar al rival y al final da mas importancia
        * a conseguir un mayor numero de fichas.
        *
        * objetivo: conseguir posiciones favorables y
        * reducir las oportunidades del adversario.
        */

        Player opp = Opponent(pl);
        Token my_token = Tk(pl);
        Token opp_token = Tk(opp);

        //matriz de pesos
        float weights[8][8] = {
            {120,-20, 20,  5,  5, 20,-20,120},
            {-20,-40, -5, -5, -5, -5,-40,-20},
            { 20, -5, 15,  3,  3, 15, -5, 20},
            {  5, -5,  3,  3,  3,  3, -5,  5},
            {  5, -5,  3,  3,  3,  3, -5,  5},
            { 20, -5, 15,  3,  3, 15, -5, 20},
            {-20,-40, -5, -5, -5, -5,-40,-20},
            {120,-20, 20,  5,  5, 20,-20,120}
        };

        //actualizacion de pesos (cuando ocupamos una esquina sus consecutivas tienen un mayor peso)
        int corners[4][2] = {
            {0,0}, {0,7}, {7,0}, {7,7}
        };

        for (int i = 0; i < 4; i++) {

            int r = corners[i][0];
            int c = corners[i][1];

            Square esquina = {
                char('1' + r), char('A' + c)
            };

            //si la esquina ya esta ocupada, sus casillas vecinas dejan de ser peligrosas
            if (b.Content(esquina) != e) {
                int dr, dc;

                if (r == 0)
                    dr = 1;
                else
                    dr = -1;

                if (c == 0)
                    dc = 1;
                else
                    dc = -1;

                weights[r][c + dc] = 30;
                weights[r + dr][c] = 30;
                weights[r + dr][c + dc] = 20;
            }
        }

        //evaluar posiciones (sumamos las fichas y restamos los del final, tambien contamos fichas y esquinas)
        float posicion = 0;

        int mis_fichas = 0;
        int fichas_rival = 0;

        int esquinas_mias = 0;
        int esquinas_rival = 0;

        for (int r = 0; r < 8; r++) {
            for (int c = 0; c < 8; c++) {

                Square casilla = {
                    char('1' + r), char('A' + c)
                };

                Token contenido = b.Content(casilla);

                bool es_esquina =
                    (r == 0 || r == 7) &&
                    (c == 0 || c == 7);

                if (contenido == my_token) {

                    posicion += weights[r][c];
                    mis_fichas++;

                    if (es_esquina)
                        esquinas_mias++;

                } else if (contenido == opp_token) {

                    posicion -= weights[r][c];
                    fichas_rival++;

                    if (es_esquina)
                        esquinas_rival++;
                }
            }
        }

        //movilidad (buscamos tener mas movimientos que el rival, para limitar sus opciones)
        Sqlist mis_jugadas = b.ValidMoves(pl);
        Sqlist jugadas_rival = b.ValidMoves(opp);

        int mis_movimientos = mis_jugadas.size();
        int movimientos_rival = jugadas_rival.size();

        int movilidad = mis_movimientos - movimientos_rival;

        //calidad de jugadas (buscamos la casilla con mayor peso a la que pueda jugar cada jugador, asi dejamos al rival sin movimientos valiosos)
        float mejor_mia = -1000;
        float mejor_rival = -1000;

        for (Square casilla : mis_jugadas) {

            int r = casilla.first - '1';
            int c = casilla.second - 'A';

            if (weights[r][c] > mejor_mia)
                mejor_mia = weights[r][c];
        }

        for (Square casilla : jugadas_rival) {

            int r = casilla.first - '1';
            int c = casilla.second - 'A';

            if (weights[r][c] > mejor_rival)
                mejor_rival = weights[r][c];
        }

        //si un jugador no puede mover, su mayor puntuacion = 0
        if (mis_movimientos == 0)
            mejor_mia = 0;

        if (movimientos_rival == 0)
            mejor_rival = 0;

        float calidad_jugadas = mejor_mia - mejor_rival;

        //esquinas y diferencias de fichas
        int control_esquinas = esquinas_mias - esquinas_rival;
        int diferencia_fichas = mis_fichas - fichas_rival;
        int ocupadas = mis_fichas + fichas_rival;

        //si nadie puede jugar, la partida ha terminado, ganar importa mas que cualquier peso.
        if (mis_movimientos == 0 && movimientos_rival == 0) {

            if (diferencia_fichas > 0)
                return 100000 + diferencia_fichas;

            if (diferencia_fichas < 0)
                return -100000 + diferencia_fichas;

            return 0;
        }

        //fases de la partida, cambiamos los pesos segun la cantidad de fichas
        float total_score = 0;

        if (ocupadas <= 20) {

            //INICIO: priorizar posicion y evitar malas jugadas
            total_score = posicion + 15 * movilidad + 100 * control_esquinas + 2 * calidad_jugadas;

        } else if (ocupadas <= 52) {

            //MEDIO: limitar al rival y buscar jugadas favorables
            total_score =
                posicion +
                25 * movilidad +
                120 * control_esquinas +
                3 * calidad_jugadas;

        } else {

            //FINAL: importan especialmente las fichas
            total_score = 0.3f * posicion + 10 * movilidad + 100 * control_esquinas + 2 * calidad_jugadas + 20 * diferencia_fichas;
        }

        return total_score;
    }

}



