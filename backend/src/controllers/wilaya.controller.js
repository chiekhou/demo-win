const wilayaService = require('../services/wilaya.service');
const { ApiResponse } = require('../utils');

class WilayaController {
  /**
   * Get all wilayas
   * GET /api/v1/wilayas
   */
  async getAll(req, res, next) {
    try {
      const { communes } = req.query;
      const includeCommunes = communes === 'true' || communes === '1';

      const wilayas = await wilayaService.getAllWilayas({
        includeCommunes,
        activeOnly: true
      });

      ApiResponse.success(wilayas, 'Wilayas retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get wilaya by ID
   * GET /api/v1/wilayas/:id
   */
  async getById(req, res, next) {
    try {
      const { id } = req.params;
      const wilaya = await wilayaService.getWilayaById(id, {
        includeCommunes: true
      });

      ApiResponse.success(wilaya, 'Wilaya retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get wilaya by code
   * GET /api/v1/wilayas/code/:code
   */
  async getByCode(req, res, next) {
    try {
      const { code } = req.params;
      const wilaya = await wilayaService.getWilayaByCode(code, {
        includeCommunes: true
      });

      ApiResponse.success(wilaya, 'Wilaya retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get communes by wilaya
   * GET /api/v1/wilayas/:id/communes
   */
  async getCommunes(req, res, next) {
    try {
      const { id } = req.params;
      const communes = await wilayaService.getCommunesByWilaya(id);

      ApiResponse.success(communes, 'Communes retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Search wilayas
   * GET /api/v1/wilayas/search?q=alger
   */
  async search(req, res, next) {
    try {
      const { q } = req.query;
      
      if (!q || q.length < 2) {
        return ApiResponse.success([], 'Search query too short').send(res);
      }

      const wilayas = await wilayaService.searchWilayas(q);

      ApiResponse.success(wilayas, 'Search results').send(res);
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new WilayaController();
