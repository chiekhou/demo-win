const categoryService = require('../services/category.service');
const { ApiResponse } = require('../utils');

class CategoryController {
  /**
   * Get all categories
   * GET /api/v1/categories
   */
  async getAll(req, res, next) {
    try {
      const { subcategories, count } = req.query;
      const includeSubcategories = subcategories === 'true' || subcategories === '1';
      const withCount = count === 'true' || count === '1';

      const categories = await categoryService.getAllCategories({
        includeSubcategories,
        activeOnly: true,
        withCount
      });

      ApiResponse.success(categories, 'Categories retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get category by ID
   * GET /api/v1/categories/:id
   */
  async getById(req, res, next) {
    try {
      const { id } = req.params;
      const category = await categoryService.getCategoryById(id, {
        includeSubcategories: true
      });

      ApiResponse.success(category, 'Category retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get category by slug
   * GET /api/v1/categories/slug/:slug
   */
  async getBySlug(req, res, next) {
    try {
      const { slug } = req.params;
      const category = await categoryService.getCategoryBySlug(slug, {
        includeSubcategories: true
      });

      ApiResponse.success(category, 'Category retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get subcategories by category
   * GET /api/v1/categories/:id/subcategories
   */
  async getSubcategories(req, res, next) {
    try {
      const { id } = req.params;
      const subcategories = await categoryService.getSubcategoriesByCategory(id);

      ApiResponse.success(subcategories, 'Subcategories retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get subcategory by ID
   * GET /api/v1/subcategories/:id
   */
  async getSubcategoryById(req, res, next) {
    try {
      const { id } = req.params;
      const subcategory = await categoryService.getSubcategoryById(id);

      ApiResponse.success(subcategory, 'Subcategory retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Get subcategory by slug
   * GET /api/v1/subcategories/slug/:slug
   */
  async getSubcategoryBySlug(req, res, next) {
    try {
      const { slug } = req.params;
      const subcategory = await categoryService.getSubcategoryBySlug(slug);

      ApiResponse.success(subcategory, 'Subcategory retrieved successfully').send(res);
    } catch (error) {
      next(error);
    }
  }

  /**
   * Search categories
   * GET /api/v1/categories/search?q=restaurant
   */
  async search(req, res, next) {
    try {
      const { q } = req.query;
      
      if (!q || q.length < 2) {
        return ApiResponse.success({ categories: [], subcategories: [] }, 'Search query too short').send(res);
      }

      const results = await categoryService.searchCategories(q);

      ApiResponse.success(results, 'Search results').send(res);
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new CategoryController();
