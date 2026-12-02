package es.uv.is2.cafe.eventos;
import es.uv.is2.cafe.dominio.Modelo.Pedido;
import java.util.Objects;
public record PedidoConfirmado(Pedido pedido) { public PedidoConfirmado { Objects.requireNonNull(pedido); } }
