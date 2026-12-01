// Normalisation des paramètres de pagination
function extrairePagination(query = {}) {
  const page = Math.max(1, Number.parseInt(query.page, 10) || 1);
  const limite = Math.min(100, Math.max(1, Number.parseInt(query.limite, 10) || 20));
  return { page, limite, offset: (page - 1) * limite };
}

function metaPagination(total, page, limite) {
  const totalNombre = Number(total) || 0;
  return {
    page,
    limite,
    total: totalNombre,
    totalPages: Math.max(1, Math.ceil(totalNombre / limite)),
  };
}

module.exports = { extrairePagination, metaPagination };
